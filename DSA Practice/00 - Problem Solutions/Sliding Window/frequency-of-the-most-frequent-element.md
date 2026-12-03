# Frequency of the Most Frequent Element

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: recomputing window sums from scratch versus sorting once and sliding a window with an O(1) running-sum cost formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/frequency-of-the-most-frequent-element  
Code editor: https://algorithmxlr8.io/solve-dsa/frequency-of-the-most-frequent-element

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, you may perform at most k operations, each incrementing a single element by 1 (any element, any number of times, in any order). Return the maximum possible frequency of any element after performing these operations.

![](../images/frequency-of-the-most-frequent-element/1785007882047-175326768.png)

*Sort first, then grow/shrink a window by the cost of raising every element to the window's max*

| Aspect | Detail |
|---|---|
| Input | An integer array nums, and an integer k (the maximum number of +1 operations allowed, spent anywhere) |
| Output | The highest achievable frequency of any single value after spending at most k operations |
| Goal | Find this without simulating every possible way to spend the k operations |
| Constraints | 1 <= nums.length <= 10^5; 1 <= nums[i] <= 10^5; 1 <= k <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only increments are allowed, never decrements | The cheapest way to make several numbers equal is always to raise them all up to the LARGEST among them |
| Looking for the largest group makeable within a total operation budget | Sort first, then a variable-size sliding window, since equal values after raising must have started as a contiguous sorted stretch |
| The window's "cost" changes non-trivially as it grows or shrinks | Maintain a running sum of the window so cost can be computed in O(1) per step, rather than resumming from scratch |

---

## 3. Understand the Problem

Given an integer array nums and an integer k, using at most k total +1 operations (spent freely across any elements), find the highest achievable frequency of any single value.

> **Analogy: Topping Up Coins to Match the Tallest Stack**
> 
> Like having several stacks of coins of different heights and a limited number of extra coins to add. To make the most stacks the same height, sort the stacks and pick a contiguous run, topping every shorter stack in that run up to the tallest one in it; that always costs less than raising to any taller target outside the run.

![](../images/frequency-of-the-most-frequent-element/1785007884395-497426533.png)

*Sort the values; raising a contiguous stretch up to its own largest member is always the cheapest way to equalize it*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 4], k = 5

| Step | Result | Why |
|---|---|---|
| Sorted: [1, 2, 4]. Raise 1 and 2 up to 4: costs (4-1)+(4-2) = 5 | A group of 3 fours, using exactly the full budget of k=5 | This uses exactly k=5 operations to make all 3 elements equal to 4 |
| Answer | 3 | All 3 elements can be made equal using exactly the allowed budget |

### Example: nums = [1, 4, 8, 13], k = 5

| Step | Result | Why |
|---|---|---|
| Sorted: [1, 4, 8, 13]. Raise 1 up to 4: costs 3 (within budget); trying to also include 8 would cost (8-4)+(8-1) = 11, over budget | A group of 2 (values 1 and 4, both raised to 4) | No group of 3 or more sorted-adjacent elements fits within the budget of k=5 |
| Answer | 2 | This is the largest group achievable within the operation budget |

### Edge case: k is very large (larger than needed to equalize everything)

When k is at least as large as the cost of raising every element up to the maximum value in nums, the entire array can be made equal, so the answer is simply nums.length.

---

## 5. How Should We Think?

Before trying every possible group of elements to equalize, notice that only incrementing is allowed, which fixes exactly how a group should be chosen and priced.

> 💡 **Building the Intuition**
> 
> Observation 1: Since only +1 operations are allowed, equalizing any group of numbers is always cheapest by raising every member up to the group's own largest value, never higher.  
>   
> Observation 2: A group being raised to a common value doesn't need to be made of physically adjacent array elements, but after sorting, the optimal group is always a contiguous stretch, since including a smaller value never hurts and skipping a value between two chosen ones only wastes potential.  
>   
> Observation 3: This turns the problem into: sort the array, then find the longest contiguous stretch whose "raise everyone up to the stretch's maximum" cost is at most k.  
>   
> Observation 4: The cost of a window [left, right] in the sorted array is nums[right] * windowSize - sum(window), computable in O(1) using a running window sum, letting a variable-size sliding window solve this in one pass.  
>   
> Recognizing that increment-only operations always favor raising to the group's own maximum is the key step that turns this into a sortable, windowable problem.

This is a sort-then-slide pattern: sorting exposes the structure, and a variable-size sliding window with an O(1) cost formula finds the answer in one linear pass over the sorted array.

---

## 6. Brute Force Solution

After sorting, for every right endpoint, extend left as far as possible while the cost of raising the window up to nums[right] stays within budget.

### Step by step algorithm

- Sort nums so equal-after-raising groups become contiguous stretches.
- For every right endpoint, walk left backward from right, computing the raise-cost of the current window directly from its sum, stopping the moment the cost exceeds k.

**python**

```python
def max_frequency(nums, k):
    n = len(nums)
    nums = sorted(nums)
    best = 1
    for right in range(n):
        for left in range(right + 1):
            window_size = right - left + 1
            target_sum = nums[right] * window_size
            current_sum = sum(nums[left:right + 1])
            cost = target_sum - current_sum                                   # ops needed to raise every element up to nums[right]
            if cost <= k:
                best = max(best, window_size)
                break                                                          # any smaller left within budget is already covered by a larger left
    return best


if __name__ == "__main__":
    print(max_frequency([1, 4, 8, 13], 5))
```

**java**

```java
import java.util.*;

public class Main {
    int maxFrequency(int[] nums, int k) {
        int n = nums.length;
        Arrays.sort(nums);
        int best = 1;
        for (int right = 0; right < n; right++) {
            for (int left = right; left >= 0; left--) {
                int windowSize = right - left + 1;
                long targetSum = (long) nums[right] * windowSize;
                long currentSum = 0;
                for (int i = left; i <= right; i++) currentSum += nums[i];
                long cost = targetSum - currentSum;                                  // ops needed to raise every element up to nums[right]
                if (cost <= k) {
                    best = Math.max(best, windowSize);
                } else {
                    break;                                                            // a smaller (further left) window only costs more, not less
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxFrequency(new int[]{1, 4, 8, 13}, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxFrequency(vector<int>& nums, int k) {
    int n = (int)nums.size();
    sort(nums.begin(), nums.end());
    int best = 1;
    for (int right = 0; right < n; right++) {
        long long currentSum = 0;
        for (int left = right; left >= 0; left--) {
            currentSum += nums[left];
            int windowSize = right - left + 1;
            long long targetSum = (long long) nums[right] * windowSize;
            long long cost = targetSum - currentSum;                              // ops needed to raise every element up to nums[right]
            if (cost <= k) {
                best = max(best, windowSize);
            } else {
                break;                                                              // a smaller (further left) window only costs more, not less
            }
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 4, 8, 13};
    cout << maxFrequency(nums, 5) << endl;
    return 0;
}
```

### Why the code is written this way

- Sorting happens once upfront, since every subsequent cost calculation assumes a sorted array.
- The cost is recomputed directly from a fresh running sum for each right endpoint, rather than reused across endpoints.
- The inner walk stops the moment cost exceeds k, since extending further left from this same right endpoint would only cost more, never less.

---

## 7. Analyze the Brute Force

Every right endpoint is checked directly against every possible left endpoint, so the correct maximum group size is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for the sort, plus O(n squared) for the nested cost recomputation in the worst case.  
> **Space:** O(1) extra beyond the sort.

**Limitation:** recomputing the window sum from scratch for every (left, right) pair ignores that a single running sum, adjusted incrementally as the window grows and shrinks, can answer the same question in one linear pass after sorting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force recomputes the window sum from scratch for every candidate window. Instead, maintain a single running sum as right advances, adding nums[right] to it. Whenever the cost formula (nums[right] * windowSize - windowSum) exceeds k, shrink from the left, subtracting nums[left] from the running sum, until the cost is back within budget. Since left only ever moves forward and never resets, the entire pass after sorting runs in linear time.

Maintain a window with a left and right boundary over the sorted array, along with a running sum of its contents. Grow the window by advancing right and adding nums[right] to the sum. Whenever the cost of raising the window up to nums[right] exceeds k, shrink from the left, subtracting from the sum, until the cost is within budget. Track the maximum window length seen throughout.

---

## 9. Optimized Solution

Sort first, then grow the window from the right, shrinking from the left only when the raise-cost exceeds k.

### Dry run for nums = [1, 4, 8, 13] (already sorted), k = 5

| right | Value | windowSum | left | Cost = value * size - sum | Action | Best so far |
|---|---|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 1*1 - 1 = 0 | Fits (0 <= 5), window grows to [0,0] | 1 |
| 1 | 4 | 5 | 0 | 4*2 - 5 = 3 | Fits (3 <= 5), window grows to [0,1] | 2 |
| 2 | 8 | 13 | 0 -> 1 | 8*3 - 13 = 11 exceeds k=5; shrink (remove index 0, sum becomes 12); recheck 8*2 - 12 = 4, fits | Shrunk to [1,2] | 2 |
| 3 | 13 | 25 | 1 -> 2 | 13*3 - 25 = 14 exceeds k=5; shrink (remove index 1, sum becomes 21); recheck 13*2 - 21 = 5, fits | Shrunk to [2,3] | 2 |

**python**

```python
def max_frequency(nums, k):
    nums.sort()                                                              # equal values must sit together, so the window can only be a sorted stretch
    left = 0
    window_sum = 0
    best = 1
    for right in range(len(nums)):
        window_sum += nums[right]
        while nums[right] * (right - left + 1) - window_sum > k:
            window_sum -= nums[left]                                        # too costly to raise everyone up to nums[right], shrink from the left
            left += 1
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(max_frequency([1, 4, 8, 13], 5))
```

**java**

```java
import java.util.*;

public class Main {
    int maxFrequency(int[] nums, int k) {
        Arrays.sort(nums);                                                        // equal values must sit together, so the window can only be a sorted stretch
        int left = 0;
        long windowSum = 0;
        int best = 1;
        for (int right = 0; right < nums.length; right++) {
            windowSum += nums[right];
            while ((long) nums[right] * (right - left + 1) - windowSum > k) {
                windowSum -= nums[left];                                           // too costly to raise everyone up to nums[right], shrink from the left
                left++;
            }
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxFrequency(new int[]{1, 4, 8, 13}, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxFrequency(vector<int>& nums, int k) {
    sort(nums.begin(), nums.end());                                             // equal values must sit together, so the window can only be a sorted stretch
    int left = 0;
    long long windowSum = 0;
    int best = 1;
    for (int right = 0; right < (int)nums.size(); right++) {
        windowSum += nums[right];
        while ((long long) nums[right] * (right - left + 1) - windowSum > k) {
            windowSum -= nums[left];                                              // too costly to raise everyone up to nums[right], shrink from the left
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 4, 8, 13};
    cout << maxFrequency(nums, 5) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for the sort, plus O(n) for the single sliding window pass.  
> **Space:** O(1) extra beyond the sort (O(log n) to O(n) if the sort itself isn't in-place, depending on language).

### Why This Works

After sorting, nums[right] is always the largest value in any window ending at right, so the cost to make the whole window equal to it is exactly nums[right] times the window size, minus whatever sum is already present. Whenever this exceeds k, the window is too expensive, and shrinking from the left (the cheapest members to drop, since they contribute least toward matching the target) is the correct way to reduce cost.

| Case | What happens |
|---|---|
| Cost of raising window to nums[right] is at most k | Keep growing the window by advancing right |
| Cost exceeds k | Shrink from the left until the cost is at most k again |

### Code walkthrough

- windowSum is updated every time an element enters (on growth) or leaves (on shrink) the window, always reflecting its current total.
- The shrink is a while loop, since more than one element might need to be removed from the left before the cost drops back within budget.
- best is updated after any needed shrinking, always reflecting a currently-affordable window's true size.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recompute sum per window) | O(n squared) | O(1) extra | Each right endpoint independently re-sums its candidate windows |
| Optimized (sort + variable-size sliding window) | O(n log n) | O(1) extra | A running sum lets cost be computed in O(1) per step after the initial sort |

---

## 11. Key Takeaways

This problem hinges on recognizing that increment-only operations always favor raising a group up to its own maximum, which turns an apparently combinatorial question into a sort-then-slide sliding window.

### Common mistakes

- Trying to raise a chosen group up to some value other than its own maximum, which is never cheaper under increment-only operations.
- Forgetting to sort first, without which equal-after-raising groups are not guaranteed to be contiguous.
- Recomputing the window sum from scratch on every step instead of maintaining it incrementally, which reintroduces the brute force's quadratic cost.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums has only 1 element | The answer is always 1, since a single element already has frequency 1 |
| k = 0 | The answer is the frequency of the most common existing value, since no operations can be spent at all |
| k is large enough to equalize the whole array | The answer is nums.length |

### Interview tips

- State explicitly why raising to the group's own maximum (rather than any other target) is always optimal under increment-only operations, since this justification is the crux of the problem.

> **If The Interviewer Says This, Think This**
> 
> "Only increment operations, limited total budget, maximize how many elements can be made equal" points toward sorting first, then a variable-size sliding window with an O(1) cost formula based on a running sum.

### Interview Follow-up Questions

- How would this change if decrements were also allowed at the same cost? The optimal target would generally become the group's median rather than its maximum, changing the cost formula entirely.
- How would you find the actual value that ends up with the highest frequency, not just the count? Track nums[right] at the moment best is updated, since that's the value the winning window gets raised to.
- What if each operation had a different cost depending on which element it's applied to? The uniform running-sum cost formula would no longer hold, and a more general weighted approach would be needed.

### Pattern Connections

- A sort-then-slide variant of the variable-size sliding window family, alongside Minimum Size Subarray Sum and Max Consecutive Ones III, but requiring a sort as a setup step since the "window" here is over sorted values, not original array order.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (sort + variable-size sliding window): O(n log n) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** Sort first, then a variable-size sliding window with an O(1) running-sum cost formula
- **Core Idea:** Raising a group up to its own largest member is always the cheapest way to equalize it under increment-only operations
- **Time:** O(n log n)
- **Space:** O(1) extra beyond the sort
- **Most Important Observation:** Increment-only operations mean the optimal target for any group is always that group's own maximum value
- **Interview Difficulty:** Medium
- **One-line memory trick:** Sort, then slide a window whose "raise to the max" cost stays within budget

---

# Practice in the code editor

## Problem

The frequency of an element is the number of times it occurs in an array.

You are given an integer array nums and an integer k. In one operation, you can choose an index of nums and increment the element at that index by 1.

Return the maximum possible frequency of an element after performing at most k operations.

You may apply several operations to the same index, and you do not have to use all k operations. Elements can only be increased, so a group of elements can be made equal only by raising all of them to the largest value in the group. Sorting nums and using a sliding window is the usual approach.

Input format: the first line contains two integers n and k separated by a space. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the maximum possible frequency.

## Examples

**Example 1**

```
Input:  nums = [1,2,4], k = 5
Output: 3
```

Increment the first element three times and the second element two times to make nums = [4,4,4]. That uses 5 operations, and 4 has a frequency of 3.
**Example 2**

```
Input:  nums = [1,4,8,13], k = 5
Output: 2
```

There are multiple optimal solutions: increment the first element three times to make nums = [4,4,8,13] (4 has a frequency of 2), increment the second element four times to make nums = [1,8,8,13], or increment the third element five times to make nums = [1,4,13,13]. No value can reach frequency 3 with only 5 operations.
**Example 3**

```
Input:  nums = [3,9,6], k = 2
Output: 1
```

Every pair of values differs by at least 3, so with 2 operations no two elements can be made equal.

## Constraints

- `1 <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^5`
- `1 <= k <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Since only increments are allowed, the cheapest way to equalize a group of numbers is to raise them all up to the group's own largest value.

</details>

<details><summary>Hint 2</summary>

Sort the array first, so groups that can become equal after raising form contiguous stretches.

</details>

<details><summary>Hint 3</summary>

Slide a variable-size window over the sorted array, tracking a running sum so the raise-cost of the window can be computed in O(1) at every step.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the maximum possible frequency of any element after at most
    // k increment (+1) operations.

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
        int k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum possible frequency of any element after at most
        // k increment (+1) operations.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum possible frequency of any element after at most
    # k increment (+1) operations.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum possible frequency of any element after at most
// k increment (+1) operations.

```

## Sample test cases

**Test 1**

Input:

```
3 5
1 2 4
```

Expected output:

```
3
```
**Test 2**

Input:

```
4 5
1 4 8 13
```

Expected output:

```
2
```
**Test 3**

Input:

```
3 2
3 9 6
```

Expected output:

```
1
```

