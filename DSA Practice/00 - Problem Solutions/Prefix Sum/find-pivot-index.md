# Find Pivot Index

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: prefix-sum · Category: Prefix Sum

> Brute force to optimized: resumming both sides at every index versus a running left sum with an algebraically derived right sum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-pivot-index  
Code editor: https://algorithmxlr8.io/solve-dsa/find-pivot-index

## 1. Problem Statement

Given an array of integers **nums**, find the pivot index: the index where the sum of every element strictly to its left equals the sum of every element strictly to its right. If no such index exists, return -1. If multiple pivot indices exist, return the leftmost one.

![](../images/find-pivot-index/1784971598772-500310482.png)

*The right side is always derivable as total minus the running left sum minus the current element*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | The leftmost index where the left sum equals the right sum, or -1 if none exists |
| Goal | Find this efficiently, without recomputing both side sums from scratch at every candidate index |
| Constraints | 1 <= nums.length <= 10000, -1000 <= nums[i] <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need both the sum to the left and the sum to the right of every candidate index | Both sides can be derived from one known quantity: the total sum of the array |
| left sum plus current plus right sum always equals the total | No need to separately track the right sum at all, only the total and a running left sum |
| Checking every index for a balance condition | A single left-to-right pass, updating the left sum incrementally, checks every index in O(1) each |

---

## 3. Understand the Problem

Given an array of integers **nums**, find the pivot index: the index where the sum of every element strictly to its left equals the sum of every element strictly to its right. If no such index exists, return -1. If multiple pivot indices exist, return the leftmost one.

> **Analogy: Balancing a Seesaw at the Perfect Point**
> 
> Like sliding a fulcrum along a seesaw loaded with weights at fixed positions, searching for the exact point where the total weight sitting on the left side exactly balances the total weight sitting on the right.

![](../images/find-pivot-index/1784971600790-209528424.png)

*Slide the balance point until the weight on each side matches exactly*

---

## 4. Understand with Examples

### Example: nums = [1, 7, 3, 6, 5, 6]

| Step | Result | Why |
|---|---|---|
| At index 3 (value 6): left sum = 1+7+3 = 11, right sum = 5+6 = 11 | both sides equal | The elements strictly before index 3 sum to 11, and the elements strictly after index 3 also sum to 11, an exact balance |
| Answer | 3 | Index 3 is the pivot, and it happens to be the only, and therefore leftmost, valid one |

### Example: nums = [1, 2, 3]

| Step | Result | Why |
|---|---|---|
| No index balances: index 0 gives left 0, right 5; index 1 gives left 1, right 3; index 2 gives left 3, right 0 | none match | Every candidate index produces unequal left and right sums |
| Answer | -1 | No pivot index exists in this array |

### Edge case: nums = [2, 1, -1]

At index 0, the left sum is 0 (nothing exists to the left), and the right sum is 1 + (-1) = 0, so both sides balance trivially, giving pivot index **0**.

---

## 5. How Should We Think?

Before summing both sides independently at every index, notice a simple but powerful identity: the left sum, the current element, and the right sum together always account for every element in the array exactly once, so they must always add up to the same fixed total.

> 💡 **Building the Intuition**
> 
> Observation 1: leftSum(i) plus nums[i] plus rightSum(i) always equals the total sum of the array, since together they cover every element exactly once, regardless of which index i is being considered.  
>   
> Observation 2: This means rightSum(i) can always be recovered as total minus leftSum(i) minus nums[i], without ever needing to separately scan or track the right portion at all.  
>   
> Observation 3: leftSum(i) itself can be built incrementally while scanning left to right, since leftSum(i) is just leftSum(i-1) plus nums[i-1], the same running-total idea as a plain prefix sum.  
>   
> Observation 4: So a single left-to-right pass, maintaining only the running leftSum and the once-computed total, is enough to test every index's balance condition using O(1) work per index, since rightSum is always immediately derivable rather than requiring its own scan.  
>   
> Whenever a problem needs both a left-side and a right-side aggregate for every position, check whether left plus current plus right always equals a known total; if so, only one running side needs to be tracked, the other is always the total minus what is already known.

This total-minus-known trick is the same insight behind computing a suffix aggregate implicitly instead of building a whole separate structure for it, whenever the total is already known or cheap to compute once.

---

## 6. Brute Force Solution

For every candidate index, separately sum every element to its left and every element to its right, and compare the two sums directly.

### Step by step algorithm

- For each index i, sum every element from index 0 up to, but not including, i for the left sum.
- Sum every element from index i plus 1 to the end for the right sum.
- If they are equal, i is a pivot index; return the first one found.

**python**

```python
def pivot_index(nums):
    n = len(nums)
    for i in range(n):
        left_sum = sum(nums[:i])                                  # resums the left side from scratch every time
        right_sum = sum(nums[i + 1:])                                # resums the right side from scratch every time
        if left_sum == right_sum:
            return i
    return -1


if __name__ == "__main__":
    print(pivot_index([1, 7, 3, 6, 5, 6]))
```

**java**

```java
import java.util.*;

public class Main {
    int pivotIndex(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            int leftSum = 0;
            for (int j = 0; j < i; j++) leftSum += nums[j];                // resums the left side from scratch every time
            int rightSum = 0;
            for (int j = i + 1; j < n; j++) rightSum += nums[j];             // resums the right side from scratch every time
            if (leftSum == rightSum) return i;
        }
        return -1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.pivotIndex(new int[]{1, 7, 3, 6, 5, 6}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int pivotIndex(vector<int>& nums) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {
        int leftSum = 0;
        for (int j = 0; j < i; j++) leftSum += nums[j];                  // resums the left side from scratch every time
        int rightSum = 0;
        for (int j = i + 1; j < n; j++) rightSum += nums[j];               // resums the right side from scratch every time
        if (leftSum == rightSum) return i;
    }
    return -1;
}

int main() {
    vector<int> nums = {1, 7, 3, 6, 5, 6};
    cout << pivotIndex(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The left sum stops right before index i, since the pivot condition explicitly excludes the pivot element itself from either side.
- The right sum starts at i plus 1, similarly excluding the pivot element itself, since it belongs to neither the left nor the right side by definition.
- The function returns the first index found satisfying the balance condition, directly matching the requirement to return the leftmost pivot index, without needing to search further once one is found.

---

## 7. Analyze the Brute Force

Every candidate index's true left and right sums are directly computed and compared, so the correct leftmost pivot index is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each index re-sums up to n elements across both sides.  
> **Space:** O(1) extra, not counting the recomputation cost itself.

**Limitation:** leftSum(i) and rightSum(i) can both be derived from information already known or cheap to maintain, the total sum of the array and a single running left sum, without ever re-scanning either side from scratch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats the left and right sums at every index as two entirely fresh calculations, but both are tightly constrained by one simple fact: together with the element at that index, they must always add up to the same fixed total sum of the array. That constraint means the right sum was never actually independent information at all, it was always fully determined the moment the left sum and the current element were known. Maintaining just one running quantity, the left sum, incrementally as the array is scanned, and deriving the right sum algebraically at each step, replaces two separate O(n) scans per index with two O(1) operations per index, a single subtraction and a single addition.

Compute the total sum of the array once, up front. Then scan left to right, maintaining a running leftSum. At each index, the right sum is simply total minus leftSum minus the current element, so both sides of the balance check are available without a second scan. If they match, that index is the pivot.

---

## 9. Optimized Solution

Maintain a running left sum while scanning once, deriving the right sum algebraically at every index.

### Dry run for nums = [1, 7, 3, 6, 5, 6], total = 28

| Index | leftSum so far | rightSum = total - leftSum - nums[i] | Balanced? | Why |
|---|---|---|---|---|
| 0 | 0 | 28 - 0 - 1 = 27 | no (0 vs 27) | Nothing has been added to leftSum yet, while nearly the entire array remains on the right |
| 1 | 1 | 28 - 1 - 7 = 20 | no (1 vs 20) | leftSum has grown by nums[0], but the right side is still much larger |
| 2 | 8 | 28 - 8 - 3 = 17 | no (8 vs 17) | leftSum now includes nums[0] and nums[1], but still trails the right side |
| 3 | 11 | 28 - 11 - 6 = 11 | yes (11 vs 11) | leftSum has caught up exactly to what remains on the right once nums[3] itself is excluded, a true balance |

**python**

```python
def pivot_index(nums):
    total = sum(nums)
    left_sum = 0
    for i, num in enumerate(nums):
        right_sum = total - left_sum - num                          # derived directly, never scanned
        if left_sum == right_sum:
            return i
        left_sum += num                                                # grow the running left sum for the next index
    return -1


if __name__ == "__main__":
    print(pivot_index([1, 7, 3, 6, 5, 6]))
```

**java**

```java
import java.util.*;

public class Main {
    int pivotIndex(int[] nums) {
        int total = 0;
        for (int num : nums) total += num;
        int leftSum = 0;
        for (int i = 0; i < nums.length; i++) {
            int rightSum = total - leftSum - nums[i];                        // derived directly, never scanned
            if (leftSum == rightSum) return i;
            leftSum += nums[i];                                                // grow the running left sum for the next index
        }
        return -1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.pivotIndex(new int[]{1, 7, 3, 6, 5, 6}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int pivotIndex(vector<int>& nums) {
    int total = 0;
    for (int num : nums) total += num;
    int leftSum = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        int rightSum = total - leftSum - nums[i];                          // derived directly, never scanned
        if (leftSum == rightSum) return i;
        leftSum += nums[i];                                                  // grow the running left sum for the next index
    }
    return -1;
}

int main() {
    vector<int> nums = {1, 7, 3, 6, 5, 6};
    cout << pivotIndex(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to find the total, one pass to check every index.  
> **Space:** O(1) extra.

### Why This Works

Since leftSum(i) plus nums[i] plus rightSum(i) always equals the fixed total sum of the array, rightSum(i) is always exactly total minus leftSum(i) minus nums[i], a direct algebraic consequence that holds at every index without needing to verify it separately. Because leftSum only ever grows by exactly one element per step, and always represents the true sum of everything strictly before the current index at the moment it is checked, the derived rightSum is always correct too.

| Quantity | How it is obtained |
|---|---|
| leftSum at index i | Maintained incrementally: leftSum at i equals leftSum at i minus 1 plus nums[i minus 1] |
| rightSum at index i | Derived algebraically as total minus leftSum at i minus nums[i], never scanned directly |

### Code walkthrough

- total is computed once, in a single pass, before the main scanning loop begins.
- leftSum starts at 0, correctly representing the empty left side for index 0, and is only updated after checking the current index, so it always reflects the sum strictly before the current position when the check happens.
- The balance check is evaluated fresh at every index, immediately returning that index the moment it succeeds, guaranteeing the leftmost valid pivot is found first.
- leftSum is only incremented after the check for the current index, correctly preparing it to represent the left sum for the next index in the following iteration.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (resum both sides every time) | O(n squared) | O(1) | Every index rescans potentially the entire array twice |
| Optimized (running leftSum, derived rightSum) | O(n) | O(1) | One pass to find the total, one pass to check every index, no rescanning |

---

## 11. Key Takeaways

This problem rewards spotting a simple algebraic identity, left plus current plus right equals a fixed total, that eliminates the need to track two related quantities independently when tracking just one, plus the known total, is always enough.

### Common mistakes

- Forgetting to exclude nums[i] itself from both the left and right sums, since the pivot condition explicitly compares only the strictly-left and strictly-right portions, not including the pivot element.
- Updating leftSum before checking the current index's balance condition, instead of after, which would incorrectly include the current element in its own left sum.
- Returning the last balancing index found instead of the first, when the problem specifically requires the leftmost pivot index.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A pivot at index 0 | Correctly handled since leftSum starts at 0, matching the definition of an empty left side |
| A pivot at the last index | Correctly handled since the derived right sum naturally evaluates to 0 there, as total minus leftSum minus nums[i] leaves nothing over |

### Interview tips

- Explicitly state the identity leftSum plus nums[i] plus rightSum equals the total sum before writing any code, since deriving the optimized approach directly from that one equation is the entire insight.

> **If The Interviewer Says This, Think This**
> 
> "Compare a left-side aggregate to a right-side aggregate at every position" points toward checking whether left plus current plus right always equals a fixed total; if so, track only one side, since the other is always derivable by subtraction.

### Interview Follow-up Questions

- How would this change if the pivot condition used products instead of sums? The same total-minus-known trick still works using a running left product and a total product, as long as zero values are handled carefully, since a zero would otherwise break the division needed to derive the right side.
- What if the array could be updated between pivot-index queries? A plain running sum breaks down under updates; a Fenwick tree or segment tree would let both range sums and pivot-style queries be answered efficiently after updates.
- How would you find all pivot indices, not just the leftmost? Continue the same single scan without returning early, collecting every index where the balance condition holds instead of stopping at the first.

### Pattern Connections

- Same "total minus known equals unknown" trick as computing a suffix aggregate implicitly from a running prefix total and the overall total, without building a separate suffix array.
- Same single running accumulator technique as Running Sum of 1d Array, just paired here with an equality check derived from the total.
- Same "exploit an identity to avoid tracking two related quantities separately" insight used in Product of Array Except Self, which similarly derives one side from information already available.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (running leftSum, derived rightSum): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Total-sum-derived right side, combined with an incrementally maintained running left sum
- **Core Idea:** Since leftSum plus nums[i] plus rightSum always equals the fixed total, only leftSum needs to be tracked; rightSum is always total minus leftSum minus nums[i]
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Whenever left plus current plus right sums to a known fixed total, only one side needs active tracking; the other is always recoverable by subtraction
- **Interview Difficulty:** Easy
- **One-line memory trick:** rightSum is never scanned, it is always total minus leftSum minus nums[i]

---

# Practice in the code editor

## Problem

Given an array of integers nums, calculate the pivot index of this array.

The pivot index is the index where the sum of all the numbers strictly to the left of the index is equal to the sum of all the numbers strictly to the index's right. The element at the pivot index itself is not part of either sum.

If the index is on the left edge of the array, then the left sum is 0 because there are no elements to the left. This also applies to the right edge of the array.

Return the leftmost pivot index. If no such index exists, return -1. Because values can be negative, more than one index may satisfy the condition; in that case the smallest index is the answer.

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the leftmost pivot index, or -1 if there is none.

## Examples

**Example 1**

```
Input:  nums = [1,7,3,6,5,6]
Output: 3
```

The pivot index is 3. Left sum = nums[0] + nums[1] + nums[2] = 1 + 7 + 3 = 11. Right sum = nums[4] + nums[5] = 5 + 6 = 11. No smaller index works: index 0 gives 0 vs 27, index 1 gives 1 vs 20, index 2 gives 8 vs 17.
**Example 2**

```
Input:  nums = [1,2,3]
Output: -1
```

Index 0 gives 0 vs 5, index 1 gives 1 vs 3 and index 2 gives 3 vs 0. There is no index that satisfies the conditions in the problem statement.
**Example 3**

```
Input:  nums = [2,1,-1]
Output: 0
```

The pivot index is 0. Left sum = 0 (no elements to the left of index 0). Right sum = nums[1] + nums[2] = 1 + (-1) = 0.

## Constraints

- `1 <= nums.length <= 10^4`
- `-1000 <= nums[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Recomputing the left and right sums from scratch for every candidate index is correct but wasteful, since most of that work repeats across nearby indices.

</details>

<details><summary>Hint 2</summary>

Compute the total sum of the whole array once. Then, scanning left to right, keep a running left-sum; the corresponding right-sum for the current index is simply total minus left-sum minus the current element.

</details>

<details><summary>Hint 3</summary>

Check the pivot condition (left-sum equals the computed right-sum) at each position before adding that position's value into the running left-sum for the next iteration.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the leftmost index where the sum of elements to its left equals
    // the sum of elements to its right, or -1 if none exists.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the leftmost index where the sum of elements to its left equals
        // the sum of elements to its right, or -1 if none exists.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the leftmost index where the sum of elements to its left equals
    # the sum of elements to its right, or -1 if none exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the leftmost index where the sum of elements to its left equals
// the sum of elements to its right, or -1 if none exists.

```

## Sample test cases

**Test 1**

Input:

```
6
1 7 3 6 5 6
```

Expected output:

```
3
```
**Test 2**

Input:

```
3
1 2 3
```

Expected output:

```
-1
```
**Test 3**

Input:

```
3
2 1 -1
```

Expected output:

```
0
```

