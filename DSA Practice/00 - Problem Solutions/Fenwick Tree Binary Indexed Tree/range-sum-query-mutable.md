# Range Sum Query - Mutable

Difficulty: **Intermediate** · Level 2 · 11 min read · Tags: fenwick-tree, design · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: instant updates but a full re-sum per query on a plain array versus a Fenwick tree balancing both update and sumRange to O(log n).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-sum-query-mutable  
Code editor: https://algorithmxlr8.io/solve-dsa/range-sum-query-mutable

## 1. Problem Statement

**Problem Summary:** Design a class that supports two operations on an integer array: update(index, val), which changes the value at index to val, and sumRange(left, right), which returns the sum of the elements between indices left and right, inclusive. Both operations can be called any number of times, in any order.

![](../images/range-sum-query-mutable/1785401753623-287865739.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | An initial array, then a mix of update and sumRange calls |
| Output | The result of every sumRange call |
| Goal | Support both operations quickly, even when they are interleaved many times |
| Constraints | 1 <= nums.length <= 30000; update and sumRange each called up to 30000 times |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Both point UPDATES and range SUM queries need to be fast | A Fenwick tree (binary indexed tree), built exactly for this combination |
| A plain prefix sum array would need a full O(n) rebuild after every update | A structure where both operations cost O(log n) instead of O(1) query but O(n) update, or vice versa |

---

## 3. Understand the Problem

Maintain an array that can be updated at a single position at any time, while also answering "what is the sum of this range" queries, both operations needing to be efficient even when called repeatedly and in any interleaved order.

> **Analogy: A Ledger That Supports Both Editing an Entry and Summing a Range Quickly**
> 
> Picture a running ledger of daily transactions. A plain running-total (prefix sum) array answers "sum of days i through j" instantly, but editing a single day's entry would force recomputing every running total after it. A Fenwick tree instead organizes the ledger into overlapping partial sums, so both editing a day and summing a range only ever touch a handful of entries.

![](../images/range-sum-query-mutable/1785401755523-774736568.png)

*A Fenwick tree: every update or query touches only O(log n) nodes*

---

## 4. Understand with Examples

### Example: nums = [1,3,5]

sumRange(0,2) returns 9 (1+3+5). After update(1,2), the array becomes [1,2,5], and sumRange(0,2) now returns 8 (1+2+5).

---

## 5. How Should We Think?

Before choosing between a plain array (fast update, slow range sum) or a plain prefix sum array (fast range sum, slow update), notice a data structure exists that makes both operations efficient at once.

> 💡 **Building the Intuition**
> 
> Observation 1: A plain array supports O(1) updates but O(n) range sums (adding up every element in the range each time).  
>   
> Observation 2: A plain prefix sum array supports O(1) range sums but O(n) updates (every later prefix sum shifts when one element changes).  
>   
> Observation 3: A Fenwick tree splits responsibility for each index among O(log n) "partial sum" nodes, so that both updating a value and querying a prefix sum only ever touch O(log n) of those nodes.  
>   
> Observation 4: A range sum, sumRange(i, j), is then just prefix(j) minus prefix(i minus 1), two O(log n) prefix queries.

This leads to maintaining a Fenwick tree alongside the array: update adjusts the tree by the change in value, and sumRange combines two O(log n) prefix queries.

---

## 6. Brute Force Solution

Keep a plain array. On update, simply overwrite the value. On sumRange, add up every element in the range directly, from scratch.

### Step by step algorithm

- Store nums as a plain array.
- update(i, val): set nums[i] to val directly.
- sumRange(i, j): loop from i to j, summing every element directly.

![](../images/range-sum-query-mutable/1785401756959-515894061.png)

*Brute force flow: instant updates, but a full re-sum for every range query*

**python**

```python
class NumArray:
    def __init__(self, nums):
        self.nums = list(nums)

    def update(self, index, val):
        self.nums[index] = val                 # O(1) update

    def sum_range(self, left, right):
        return sum(self.nums[left:right + 1])   # re-sum the whole range every time
```

**java**

```java
public class NumArray {
    int[] nums;

    NumArray(int[] nums) {
        this.nums = nums.clone();
    }

    void update(int index, int val) {
        nums[index] = val;                        // O(1) update
    }

    int sumRange(int left, int right) {
        int sum = 0;
        for (int i = left; i <= right; i++) sum += nums[i];  // re-sum the whole range every time
        return sum;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumArray {
public:
    vector<int> nums;

    NumArray(vector<int>& nums) : nums(nums) {}

    void update(int index, int val) {
        nums[index] = val;                          // O(1) update
    }

    int sumRange(int left, int right) {
        int sum = 0;
        for (int i = left; i <= right; i++) sum += nums[i];   // re-sum the whole range every time
        return sum;
    }
};
```

### Why the code is written this way

- update is trivially fast, a single array write.
- sumRange recomputes the sum of its range from scratch every single time, with no memory of previous queries.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) per update, but O(n) per sumRange in the worst case.  
> **Space:** O(n).

**Limitation:** if sumRange is called far more often than update, or on large ranges, repeatedly re-summing from scratch becomes the bottleneck; a structure that keeps both operations sub-linear is needed.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a plain array is not enough here: fast updates come at the cost of slow range sums, since nothing about earlier queries is remembered.  
>   
> Why a plain prefix sum array is not enough either: it flips the tradeoff, sums become instant, but a single update would need to shift every later prefix sum.  
>   
> What structure balances both: a Fenwick tree, where each index's contribution is split across O(log n) overlapping nodes, so an update only needs to adjust O(log n) of them, and a prefix sum query only needs to combine O(log n) of them.  
>   
> The core idea: maintain a Fenwick tree; update adjusts it by the DIFFERENCE between the old and new value, and sumRange(i, j) is prefix(j) minus prefix(i minus 1), each an O(log n) operation.

Build a Fenwick tree from the initial array. On update(i, val), compute the delta between val and the current value at i, and add that delta into the Fenwick tree at position i. On sumRange(i, j), compute the prefix sum up to j, minus the prefix sum up to i minus 1, both O(log n) Fenwick tree queries.

---

## 9. Optimized Solution

### Dry run for nums = [1,3,5]

| Call | What happens |
|---|---|
| sumRange(0,2) | prefix(2) minus prefix(-1) = 9 minus 0 = 9 |
| update(1,2) | delta = 2 minus 3 = -1; Fenwick tree adjusted by -1 at index 1 |
| sumRange(0,2) | prefix(2) minus prefix(-1) = 8 minus 0 = 8 |

![](../images/range-sum-query-mutable/1785401758545-846488071.png)

*Optimized flow: Fenwick tree updates and prefix queries, both O(log n)*

**python**

```python
class NumArray:
    def __init__(self, nums):
        self.n = len(nums)
        self.nums = list(nums)
        self.bit = [0] * (self.n + 1)
        for i, v in enumerate(nums):
            self._add(i, v)

    def _add(self, i, delta):
        i += 1
        while i <= self.n:
            self.bit[i] += delta
            i += i & (-i)

    def _prefix(self, i):
        i += 1
        s = 0
        while i > 0:
            s += self.bit[i]
            i -= i & (-i)
        return s

    def update(self, index, val):
        delta = val - self.nums[index]         # adjust the tree by just the change
        self.nums[index] = val
        self._add(index, delta)

    def sum_range(self, left, right):
        return self._prefix(right) - (self._prefix(left - 1) if left > 0 else 0)
```

**java**

```java
public class NumArray {
    int n;
    int[] nums, bit;

    NumArray(int[] nums) {
        n = nums.length;
        this.nums = nums.clone();
        bit = new int[n + 1];
        for (int i = 0; i < n; i++) add(i, nums[i]);
    }

    void add(int i, int delta) {
        for (i++; i <= n; i += i & (-i)) bit[i] += delta;
    }

    int prefix(int i) {
        int s = 0;
        for (i++; i > 0; i -= i & (-i)) s += bit[i];
        return s;
    }

    void update(int index, int val) {
        int delta = val - nums[index];             // adjust the tree by just the change
        nums[index] = val;
        add(index, delta);
    }

    int sumRange(int left, int right) {
        return prefix(right) - (left > 0 ? prefix(left - 1) : 0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class NumArray {
public:
    int n;
    vector<int> nums, bit;

    NumArray(vector<int>& nums) : n(nums.size()), nums(nums), bit(nums.size() + 1, 0) {
        for (int i = 0; i < n; i++) add(i, nums[i]);
    }

    void add(int i, int delta) {
        for (i++; i <= n; i += i & (-i)) bit[i] += delta;
    }

    int prefix(int i) {
        int s = 0;
        for (i++; i > 0; i -= i & (-i)) s += bit[i];
        return s;
    }

    void update(int index, int val) {
        int delta = val - nums[index];               // adjust the tree by just the change
        nums[index] = val;
        add(index, delta);
    }

    int sumRange(int left, int right) {
        return prefix(right) - (left > 0 ? prefix(left - 1) : 0);
    }
};
```

### Why This Works

The Fenwick tree structure guarantees that both adding a delta at one position and querying a prefix sum only ever touch O(log n) nodes, since each index's value is folded into a logarithmic number of overlapping partial-sum ranges. Updating by the DIFFERENCE between old and new values keeps the tree consistent without needing to rebuild anything, and any range sum reduces to two prefix queries subtracted.

> **Time and Space Complexity**
> 
> **Time:** O(log n) per update and per sumRange.  
> **Space:** O(n) for the Fenwick tree.

---

## 10. Complexity Comparison

| Solution | update | sumRange | Interview Recommendation |
|---|---|---|---|
| Brute force (plain array) | O(1) | O(n) | Fine only if sumRange is rare or ranges are small. |
| Optimized (Fenwick tree) | O(log n) | O(log n) | The expected answer, balances both operations well. |

---

## 11. Key Takeaways

Range Sum Query - Mutable is the canonical use case for a Fenwick tree: whenever both point updates and range sum queries need to be fast, and neither can be sacrificed for the other, a Fenwick tree (or equivalently a segment tree) is the standard tool.

### Common Mistakes

- Forgetting to update by the DELTA (new value minus old value), not the new value itself, which would double-count or corrupt the tree.
- Off-by-one errors from mixing 0-indexed array positions with the Fenwick tree's naturally 1-indexed internal structure.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| sumRange(i, i) | Returns just the single value at index i. |
| Repeated updates to the same index | Each one is applied as a delta from whatever the current value was. |

### Interview Tips

Explicitly comparing the two "obvious" data structures, a plain array and a plain prefix sum array, and explaining why each fails one of the two operations, motivates why a Fenwick tree is the right tool before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"both update and range sum need to be fast"**, think: a Fenwick tree (or segment tree), balancing both to O(log n).

### Interview Follow-up Questions

- How would you support range UPDATES (not just single-point) alongside range sum queries?
- How does a segment tree compare to a Fenwick tree for this same problem?

### Pattern Connections

- Count of Range Sum and any other problem using a Fenwick tree for efficient prefix-based counting or summing.
- Segment trees, an alternative structure solving the same update-and-query balance, often with more flexibility at the cost of more code.

> **Complexity Summary**
> 
> The brute force runs update in O(1) and sumRange in O(n). The optimized Fenwick tree runs both update and sumRange in O(log n). Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a Fenwick tree (binary indexed tree), balancing point updates and range sum queries.
- **Core Idea:** update by the difference between old and new values, and answer a range sum as two prefix queries subtracted, each O(log n).
- **Time:** O(1) update / O(n) sumRange for the brute force, O(log n) for both in the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** neither a plain array nor a plain prefix sum array can make both operations fast at once; a Fenwick tree is built specifically to balance them.
- **Interview Difficulty:** a standard, well-known data structure application once Fenwick trees are familiar.
- **One line memory trick:** Fenwick tree; update by the delta, query as two prefix sums subtracted.

---

# Practice in the code editor

## Problem

Given an integer array nums, handle multiple queries of the following types:
- Update the value of an element in nums.
- Calculate the sum of the elements of nums between indices left and right inclusive where left <= right.

Implement the NumArray class:
- NumArray(int[] nums) Initializes the object with the integer array nums.
- void update(int index, int val) Updates the value of nums[index] to be val.
- int sumRange(int left, int right) Returns the sum of the elements of nums between indices left and right inclusive (i.e. nums[left] + nums[left + 1] + ... + nums[right]).

Indices start at 0 and both ends of the range are included. update replaces the old value with val (it does not add to it), and every later sumRange must see the new value. Updates and queries can come in any order, so a plain prefix sum array would need O(n) work per update; a Fenwick tree (binary indexed tree) or a segment tree supports both operations in O(log n).

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces. The third line contains q, the number of operations. Each of the next q lines is either "update index val" or "sumRange left right".

Output format: for each sumRange operation, in the given order, print the sum on its own line. update operations print nothing.

## Examples

**Example 1**

```
Input:  nums = [1,3,5], operations = [["sumRange",0,2],["update",1,2],["sumRange",0,2]]
Output: [9,8]
```

sumRange(0, 2) = 1 + 3 + 5 = 9. update(1, 2) sets nums[1] to 2, so nums = [1,2,5]. sumRange(0, 2) = 1 + 2 + 5 = 8.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `-100 <= nums[i] <= 100`
- `0 <= index < nums.length`
- `-100 <= val <= 100`
- `0 <= left <= right < nums.length`
- `At most 3 * 10^4 calls will be made to update and sumRange`

## Hints

<details><summary>Hint 1</summary>

A Fenwick tree lets both update and range-sum-query run in O(log n).

</details>

<details><summary>Hint 2</summary>

On update, adjust the tree by the DIFFERENCE between the new and old value, not the new value itself.

</details>

<details><summary>Hint 3</summary>

A range sum is prefix(right) minus prefix(left - 1).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];
    int q;
    cin >> q;

    // Write your solution here.
    // Build a Fenwick tree from nums, then process q operations:
    // "update index val" (no output) or "sumRange left right" (print the sum).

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Build a Fenwick tree from nums, then process q operations:
        // "update index val" (no output) or "sumRange left right" (print the sum).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))
    q = int(input())

    # Write your solution here.
    # Build a Fenwick tree from nums, then process q operations:
    # "update index val" (no output) or "sumRange left right" (print the sum).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const nums = data[idx++].split(/\s+/).map(Number);
const q = parseInt(data[idx++]);

// Write your solution here.
// Build a Fenwick tree from nums, then process q operations:
// "update index val" (no output) or "sumRange left right" (print the sum).

```

## Sample test cases

**Test 1**

Input:

```
3
1 3 5
3
sumRange 0 2
update 1 2
sumRange 0 2
```

Expected output:

```
9
8
```

