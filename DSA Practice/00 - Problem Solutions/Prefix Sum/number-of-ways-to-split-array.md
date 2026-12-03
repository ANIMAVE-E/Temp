# Number of Ways to Split Array

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: prefix-sum · Category: Prefix Sum

> Brute force to optimized: resumming both sides at every index versus a running left sum with an algebraically derived right sum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-ways-to-split-array  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-ways-to-split-array

## 1. Problem Statement

Given a 0-indexed integer array **nums** of length n, an index i (with i + 1 less than n) is a valid split if the sum of the first i + 1 elements is greater than or equal to the sum of the remaining elements. Return the total number of valid split indices.

![](../images/number-of-ways-to-split-array/1784971875056-195293559.png)

*Track a running left sum and derive the right sum from the total, counting every valid split*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array of length n |
| Output | The count of indices i, with 0 <= i < n - 1, where the sum up through index i is at least the sum of everything after it |
| Goal | Count this efficiently, without recomputing both side sums from scratch at every candidate index |
| Constraints | 2 <= nums.length <= 100000, -100000 <= nums[i] <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Same "left side vs right side" comparison as Find Pivot Index, just with a greater-than-or-equal instead of an equality | Reuse the exact same total-minus-running-left-sum technique |
| Need to count every valid split, not just find one | No early exit; check every candidate index and tally how many satisfy the condition |
| left sum plus right sum always equals the total | Only one running quantity, the left sum, needs to be tracked; the other is always derivable |

---

## 3. Understand the Problem

Given a 0-indexed integer array **nums** of length n, an index i (with i + 1 less than n) is a valid split if the sum of the first i + 1 elements is greater than or equal to the sum of the remaining elements. Return the total number of valid split indices.

> **Analogy: Splitting a Bill Fairly, or Unfairly, Between Two Groups**
> 
> Like sliding a divider along a line of people each holding a different amount of money, counting every position where the group on the left is holding at least as much total money as the group on the right.

![](../images/number-of-ways-to-split-array/1784971878062-722613573.png)

*Slide the divider one position at a time, counting every point where the left side still leads*

---

## 4. Understand with Examples

### Example: nums = [10, 4, -8, 7]

| Step | Result | Why |
|---|---|---|
| i=0: left=10, right=4+(-8)+7=3, 10 >= 3 | valid split | The first element alone already outweighs everything remaining |
| i=1: left=10+4=14, right=-8+7=-1, 14 >= -1 | valid split | Adding the second element grows the left side even further ahead |
| i=2: left=14+(-8)=6, right=7, 6 < 7 | not valid | The left side has fallen behind the single remaining element on the right |
| Answer | 2 | Exactly 2 of the 3 possible split points satisfy the condition |

### Example: nums = [2, 3, 1, 0]

| Step | Result | Why |
|---|---|---|
| i=0: left=2, right=3+1+0=4, 2 < 4 | not valid | The left side does not yet outweigh the rest of the array |
| i=1: left=5, right=1, 5 >= 1 | valid split | The left side has now pulled ahead |
| i=2: left=6, right=0, 6 >= 0 | valid split | With only one element remaining on the right, the left side easily leads |
| Answer | 2 | 2 of the 3 possible split points are valid |

### Edge case: nums = [1, 1]

With only two elements, the only possible split point is i = 0, giving left = 1 and right = 1; since 1 is greater than or equal to 1, this is a valid split, so the answer is **1**.

---

## 5. How Should We Think?

Before summing both sides independently at every candidate split, notice this is structurally the exact same relationship exploited in Find Pivot Index: left plus right always equals a fixed total, so only one side ever truly needs to be tracked.

> 💡 **Building the Intuition**
> 
> Observation 1: For any split index i, leftSum(i) plus rightSum(i) always equals the total sum of the entire array, since together they cover every element exactly once with nothing left out and nothing double-counted.  
>   
> Observation 2: This means rightSum(i) is always recoverable as total minus leftSum(i), with no need to separately scan or sum the right portion at all, for any candidate split point.  
>   
> Observation 3: leftSum(i) can be built incrementally while scanning left to right, growing by exactly one element at each step, the same running-total idea used throughout every prefix sum problem.  
>   
> Observation 4: So a single left-to-right pass, maintaining only the running leftSum and the once-computed total, is enough to check the validity condition at every candidate split point in O(1) work each, simply comparing leftSum against total minus leftSum.  
>   
> Whenever a problem compares a growing left-side aggregate against a shrinking right-side aggregate across every possible split point, track only the running left side and derive the right side from a known total, exactly the same trick that works whenever left plus right always sums to something fixed.

The only real difference from Find Pivot Index is that this problem counts every index satisfying an inequality, rather than searching for the first index satisfying an equality, so the scan continues all the way through instead of stopping early.

---

## 6. Brute Force Solution

For every candidate split index, separately sum the elements to its left, inclusive, and the elements to its right, and compare the two sums directly.

### Step by step algorithm

- For each index i from 0 to n minus 2, sum nums[0] through nums[i] for the left sum.
- Sum nums[i plus 1] through the end for the right sum.
- If the left sum is greater than or equal to the right sum, count this as a valid split.

**python**

```python
def ways_to_split_array(nums):
    n = len(nums)
    count = 0
    for i in range(n - 1):
        left_sum = sum(nums[:i + 1])                              # resums the left side from scratch every time
        right_sum = sum(nums[i + 1:])                                # resums the right side from scratch every time
        if left_sum >= right_sum:
            count += 1
    return count


if __name__ == "__main__":
    print(ways_to_split_array([10, 4, -8, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int waysToSplitArray(int[] nums) {
        int n = nums.length;
        int count = 0;
        for (int i = 0; i < n - 1; i++) {
            int leftSum = 0;
            for (int j = 0; j <= i; j++) leftSum += nums[j];                // resums the left side from scratch every time
            int rightSum = 0;
            for (int j = i + 1; j < n; j++) rightSum += nums[j];              // resums the right side from scratch every time
            if (leftSum >= rightSum) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.waysToSplitArray(new int[]{10, 4, -8, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int waysToSplitArray(vector<int>& nums) {
    int n = (int)nums.size();
    int count = 0;
    for (int i = 0; i < n - 1; i++) {
        int leftSum = 0;
        for (int j = 0; j <= i; j++) leftSum += nums[j];                  // resums the left side from scratch every time
        int rightSum = 0;
        for (int j = i + 1; j < n; j++) rightSum += nums[j];                // resums the right side from scratch every time
        if (leftSum >= rightSum) count++;
    }
    return count;
}

int main() {
    vector<int> nums = {10, 4, -8, 7};
    cout << waysToSplitArray(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The loop only runs up to n minus 2, never reaching the very last index, since a valid split explicitly requires at least one element remaining on the right side.
- The left sum includes index i itself, since the split condition explicitly defines the left side as the first i plus 1 elements.
- count is incremented, not overwritten, for every valid split found, since the problem asks for the total number of valid splits, not just whether one exists.

---

## 7. Analyze the Brute Force

Every candidate split index's true left and right sums are directly computed and compared, so the correct total count of valid splits is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each candidate index re-sums up to n elements across both sides.  
> **Space:** O(1) extra, not counting the recomputation cost itself.

**Limitation:** leftSum(i) and rightSum(i) can both be derived from the total sum of the array and a single running left sum, without ever re-scanning either side from scratch, exactly as in Find Pivot Index.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats the left and right sums at every candidate index as two entirely fresh calculations, but both are tightly constrained by one simple fact: together, they must always add up to the same fixed total sum of the array. That constraint means the right sum was never actually independent information at all, it was always fully determined the moment the left sum was known. Maintaining just one running quantity, the left sum, incrementally as the array is scanned, and deriving the right sum algebraically at each step, replaces two separate O(n) scans per candidate index with two O(1) operations, a single subtraction and a single comparison, continuing across the entire array instead of stopping at the first match.

Compute the total sum of the array once, up front. Then scan left to right, growing a running leftSum by one element at a time. At each candidate split index, the right sum is simply total minus leftSum, so the validity condition can be checked with a single comparison, and every valid split is counted directly.

---

## 9. Optimized Solution

Grow a running left sum while scanning once, deriving the right sum algebraically and counting every valid split.

### Dry run for nums = [10, 4, -8, 7], total = 13

| Index i | leftSum after including nums[i] | rightSum = total - leftSum | Valid split? | Why |
|---|---|---|---|---|
| 0 | 10 | 13 - 10 = 3 | yes (10 >= 3) | The first element alone already outweighs the remaining total |
| 1 | 14 | 13 - 14 = -1 | yes (14 >= -1) | Adding the second element grows the left side even further ahead of the negative remainder |
| 2 | 6 | 13 - 6 = 7 | no (6 < 7) | The left side has fallen behind what remains on the right |

**python**

```python
def ways_to_split_array(nums):
    total = sum(nums)
    left_sum = 0
    count = 0
    for i in range(len(nums) - 1):
        left_sum += nums[i]                                       # grow the running left sum to include index i
        right_sum = total - left_sum                                  # derived directly, never scanned
        if left_sum >= right_sum:
            count += 1
    return count


if __name__ == "__main__":
    print(ways_to_split_array([10, 4, -8, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int waysToSplitArray(int[] nums) {
        int total = 0;
        for (int num : nums) total += num;
        int leftSum = 0;
        int count = 0;
        for (int i = 0; i < nums.length - 1; i++) {
            leftSum += nums[i];                                            // grow the running left sum to include index i
            int rightSum = total - leftSum;                                     // derived directly, never scanned
            if (leftSum >= rightSum) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.waysToSplitArray(new int[]{10, 4, -8, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int waysToSplitArray(vector<int>& nums) {
    long long total = 0;
    for (int num : nums) total += num;
    long long leftSum = 0;
    int count = 0;
    for (int i = 0; i < (int)nums.size() - 1; i++) {
        leftSum += nums[i];                                              // grow the running left sum to include index i
        long long rightSum = total - leftSum;                                // derived directly, never scanned
        if (leftSum >= rightSum) count++;
    }
    return count;
}

int main() {
    vector<int> nums = {10, 4, -8, 7};
    cout << waysToSplitArray(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to find the total, one pass to check and count every candidate index.  
> **Space:** O(1) extra.

### Why This Works

Since leftSum(i) plus rightSum(i) always equals the fixed total sum of the array, rightSum(i) is always exactly total minus leftSum(i), a direct algebraic consequence holding at every candidate index without needing separate verification. Because leftSum only ever grows by exactly one element per step, and always represents the true sum of the first i plus 1 elements at the moment it is checked, the derived rightSum is always correct too, and the comparison against it correctly identifies every valid split.

| Quantity | How it is obtained |
|---|---|
| leftSum at index i | Maintained incrementally, growing by nums[i] at each step before the comparison |
| rightSum at index i | Derived algebraically as total minus leftSum at i, never scanned directly |

### Code walkthrough

- total is computed once, in a single pass, before the main scanning loop begins.
- leftSum is updated by adding nums[i] before the comparison at index i, since the split condition explicitly includes index i itself as part of the left side.
- The loop only checks indices up to n minus 2, correctly stopping before the very last index, since a valid split always requires at least one element remaining on the right.
- count is incremented, never reset or overwritten, every time the condition holds, correctly accumulating the total number of valid splits across the entire single pass.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (resum both sides every time) | O(n squared) | O(1) | Every candidate index rescans potentially the entire array twice |
| Optimized (running leftSum, derived rightSum) | O(n) | O(1) | One pass to find the total, one pass to check and count every candidate index |

---

## 11. Key Takeaways

This problem is a direct, count-based sibling of Find Pivot Index: the same total-minus-running-left-sum technique applies unchanged, just checking an inequality instead of an equality, and tallying every match instead of stopping at the first.

### Common mistakes

- Forgetting that a valid split explicitly requires at least one element remaining on the right side, and allowing the loop to check the very last index, which has no right side at all.
- Updating leftSum after the comparison instead of before, which would incorrectly exclude the current index's own element from its own left sum.
- Returning the first valid split found, as in Find Pivot Index, instead of counting every one of them, conflating this problem's counting requirement with a different, similar-looking search requirement.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An array of exactly 2 elements | Has exactly one possible split point, at index 0, checked once against the simple condition of comparing the two elements directly |
| Every element identical | Every split point where at least half, rounded appropriately, of the elements sit on the left becomes valid, following directly from the same leftSum versus rightSum comparison |

### Interview tips

- Explicitly connect this problem to Find Pivot Index out loud, since recognizing that the same total-minus-running-sum technique applies, just with a different comparison and a count instead of an index, demonstrates real pattern transfer rather than solving each problem from scratch.

> **If The Interviewer Says This, Think This**
> 
> "Count how many split points satisfy some left-side-versus-right-side comparison" points toward the total-minus-running-left-sum technique, exactly like Find Pivot Index, but tallying every match across the full scan instead of stopping at the first.

### Interview Follow-up Questions

- How would you find the split point that gives the largest difference between the two sides, instead of counting valid ones? Track the best, largest or smallest, difference seen during the same single pass, updating it alongside the running leftSum, instead of incrementing a counter.
- What if "valid" meant the two sides had to be exactly equal instead of left greater than or equal to right? This becomes exactly the Find Pivot Index problem, just phrased in terms of splitting rather than finding a single balancing index.
- How would this scale if nums could be updated between queries asking for the current count of valid splits? A plain running sum breaks down under updates; a Fenwick tree could maintain prefix sums efficiently, though re-deriving the full count of valid splits after an update would still require more care than a single O(log n) point update.

### Pattern Connections

- Direct sibling of Find Pivot Index, sharing the identical total-minus-running-left-sum technique, just swapping equality for a greater-than-or-equal comparison and swapping "find the first" for "count every one".
- Same single running accumulator technique as Running Sum of 1d Array and Find the Highest Altitude, just paired here with a counting condition instead of building an array or tracking a maximum.
- Same "total sum minus a running one-sided total" trick reused throughout prefix-sum problems whenever both a left and a right aggregate are needed simultaneously.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (running leftSum, derived rightSum): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Running left sum with an algebraically derived right sum, counting every index where the split condition holds
- **Core Idea:** Since leftSum plus rightSum always equals the fixed total, only leftSum needs to be tracked; rightSum is always total minus leftSum, letting every split point be checked in O(1)
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The same total-minus-known trick behind Find Pivot Index applies directly here, just counting every match across a full scan instead of returning the first one
- **Interview Difficulty:** Easy to Medium
- **One-line memory trick:** leftSum grows, rightSum is just total minus leftSum; count every point where left still leads

---

# Practice in the code editor

## Problem

You are given a 0-indexed integer array nums of length n.

nums contains a valid split at index i if the following are true:
- The sum of the first i + 1 elements is greater than or equal to the sum of the last n - i - 1 elements.
- There is at least one element to the right of i. That is, 0 <= i < n - 1.

Return the number of valid splits in nums.

Both parts of a split are non-empty: the left part is nums[0..i] and the right part is nums[i+1..n-1]. Elements may be negative, so every index from 0 to n - 2 has to be checked. The sums can reach 10^10 in absolute value, so use 64-bit integers.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print a single integer, the number of valid splits.

## Examples

**Example 1**

```
Input:  nums = [10,4,-8,7]
Output: 2
```

Split at index 0: the first part is [10] with sum 10 and the second part is [4,-8,7] with sum 3. Since 10 >= 3, i = 0 is a valid split. Split at index 1: [10,4] has sum 14 and [-8,7] has sum -1. Since 14 >= -1, i = 1 is valid. Split at index 2: [10,4,-8] has sum 6 and [7] has sum 7. Since 6 < 7, i = 2 is not valid. Thus the number of valid splits is 2.
**Example 2**

```
Input:  nums = [2,3,1,0]
Output: 2
```

Split at index 0: 2 against 3 + 1 + 0 = 4, not valid. Split at index 1: [2,3] has sum 5 and [1,0] has sum 1, valid. Split at index 2: [2,3,1] has sum 6 and [0] has sum 0, valid. So there are 2 valid splits.

## Constraints

- `2 <= nums.length <= 10^5`
- `-10^5 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Recomputing the left and right sums from scratch for every possible split point works but repeats a lot of the same additions.

</details>

<details><summary>Hint 2</summary>

Compute the total sum once. Then scan left to right, maintaining a running left-sum; the corresponding right-sum for a split right after the current position is simply total minus that running left-sum.

</details>

<details><summary>Hint 3</summary>

At each valid split position (every position except the very last, since the right side must stay non-empty), check whether the running left-sum is at least the computed right-sum, and count it if so.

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
    // Print the number of ways to split nums into a non-empty left part and
    // a non-empty right part such that sum(left) >= sum(right).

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
        // Print the number of ways to split nums into a non-empty left part and
        // a non-empty right part such that sum(left) >= sum(right).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of ways to split nums into a non-empty left part and
    # a non-empty right part such that sum(left) >= sum(right).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of ways to split nums into a non-empty left part and
// a non-empty right part such that sum(left) >= sum(right).

```

## Sample test cases

**Test 1**

Input:

```
4
10 4 -8 7
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
2 3 1 0
```

Expected output:

```
2
```

