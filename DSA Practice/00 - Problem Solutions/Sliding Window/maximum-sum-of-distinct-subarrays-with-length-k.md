# Maximum Sum of Distinct Subarrays With Length K

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rebuilding a duplicate-check set per window versus an incrementally-maintained running sum and frequency map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-sum-of-distinct-subarrays-with-length-k  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-sum-of-distinct-subarrays-with-length-k

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, find the maximum subarray sum among all contiguous subarrays of length k that have no duplicate elements. If no such subarray exists, return 0.

![](../images/maximum-sum-of-distinct-subarrays-with-length-k/1785004511253-152317478.png)

*Slide a fixed-size window, only considering windows where every element is distinct*

| Aspect | Detail |
|---|---|
| Input | An integer array nums and an integer k, the required subarray length |
| Output | The maximum sum among length-k subarrays with all distinct elements, or 0 if none exist |
| Goal | Find this efficiently, while correctly detecting duplicate elements within each window |
| Constraints | 1 <= k <= nums.length <= 10^5; 1 <= nums[i] <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The subarray length is FIXED at exactly k | A fixed-size sliding window, the same shape as Maximum Average Subarray I |
| A window is only valid if it has NO duplicate elements | Track a frequency count of values currently in the window, alongside the running sum |
| A window's validity depends on how many DISTINCT values it holds | The window is valid exactly when the number of distinct tracked values equals k, the window's own size |

---

## 3. Understand the Problem

Given an integer array nums and an integer k, find the maximum subarray sum among all contiguous subarrays of length k with no duplicate elements, or 0 if none qualify.

> **Analogy: Scoring the Best Valid k-Person Team**
> 
> Like sliding a window over a lineup of players to form every possible team of exactly k consecutive players, but instantly disqualifying any team that happens to include the same player twice.

![](../images/maximum-sum-of-distinct-subarrays-with-length-k/1785004513630-25592872.png)

*Slide the roster window, disqualify any with a repeated member, and score only the valid ones*

---

## 4. Understand with Examples

### Example: nums = [1, 5, 4, 2, 9, 9, 9], k = 3

| Step | Result | Why |
|---|---|---|
| The window [4,2,9] (indices 2-4) | sum 15, all distinct | This is the highest-summing window where no value repeats |
| The window [9,9,9] (indices 4-6) | disqualified | Every element is the same value, 9, so it has zero distinct values, not 3 |
| Answer | 15 | The best valid (all-distinct) window found |

### Example: nums = [4, 4, 4], k = 3

The only possible length-3 window is [4,4,4], which has a repeated value, so it is disqualified, leaving no valid window at all, and the answer is 0.

---

## 5. How Should We Think?

Before checking each window's uniqueness from scratch, notice this builds directly on the fixed-size sliding window shape already used for sums, adding a duplicate-detection layer on top.

> 💡 **Building the Intuition**
> 
> Observation 1: This is a fixed-size sliding window, just like Maximum Average Subarray I, so the running sum can be updated incrementally as the window slides.  
>   
> Observation 2: A window has no duplicates exactly when the number of DISTINCT values inside it equals its own size, k.  
>   
> Observation 3: Maintain a frequency map counting how many times each value currently appears within the window, updating it the same way the running sum is updated: add the entering value's count, remove the leaving value's count once it drops to zero.  
>   
> Observation 4: At every fully-formed window (once at least k elements have been processed), check whether the frequency map's size (the count of distinct values) equals k; only then is the current running sum a valid candidate for the answer.  
>   
> Combining an incrementally-updated running sum with an incrementally-updated frequency map lets both the sum and the duplicate check be answered in O(1) per slide, instead of rechecking the whole window from scratch.

This "frequency map for validity, alongside a running sum for the value" combination is a common extension of the basic fixed-size sliding window pattern.

---

## 6. Brute Force Solution

For every possible window, check directly whether all k elements are distinct, and if so, compute its sum.

### Step by step algorithm

- For every possible starting position, extract the length-k window and check whether it contains any duplicate values, using a set.
- If the window has no duplicates, compute its sum directly and compare it against the best sum found so far.

**python**

```python
def maximum_subarray_sum(nums, k):
    n = len(nums)
    best = 0
    for start in range(n - k + 1):
        window = nums[start:start + k]
        if len(set(window)) == k:                                       # every element in this window is distinct
            best = max(best, sum(window))
    return best


if __name__ == "__main__":
    print(maximum_subarray_sum([1, 5, 4, 2, 9, 9, 9], 3))
```

**java**

```java
import java.util.*;

public class Main {
    long maximumSubarraySum(int[] nums, int k) {
        int n = nums.length;
        long best = 0;
        for (int start = 0; start <= n - k; start++) {
            Set<Integer> seen = new HashSet<>();
            long sum = 0;
            boolean allDistinct = true;
            for (int i = start; i < start + k; i++) {
                if (!seen.add(nums[i])) {                                        // seen.add returns false if the value was already present
                    allDistinct = false;
                }
                sum += nums[i];
            }
            if (allDistinct) {
                best = Math.max(best, sum);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maximumSubarraySum(new int[]{1, 5, 4, 2, 9, 9, 9}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long maximumSubarraySum(vector<int>& nums, int k) {
    int n = (int)nums.size();
    long long best = 0;
    for (int start = 0; start <= n - k; start++) {
        unordered_set<int> seen;
        long long sum = 0;
        bool allDistinct = true;
        for (int i = start; i < start + k; i++) {
            if (!seen.insert(nums[i]).second) {                              // insert().second is false if the value was already present
                allDistinct = false;
            }
            sum += nums[i];
        }
        if (allDistinct) {
            best = max(best, sum);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 5, 4, 2, 9, 9, 9};
    cout << maximumSubarraySum(nums, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh set is built for every window, since duplicate-checking needs to be independent for each candidate window.
- The sum and the duplicate check are both computed within the same single pass over the current window, rather than two separate passes.
- best starts at 0 rather than negative infinity, since the problem explicitly asks for 0 when no valid window exists at all.

---

## 7. Analyze the Brute Force

Every window's true distinctness and sum are computed directly, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since each of the roughly n windows is rebuilt and rechecked from scratch.  
> **Space:** O(k) for the temporary set used per window.

**Limitation:** rebuilding a fresh set and re-summing k elements for every one of the roughly n windows repeats almost all of the same work across neighboring windows, since they share k-1 elements.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds duplicate-detection state from scratch for every window, discarding almost all of it between neighboring windows that share k-1 elements. Instead, maintain a frequency map alongside the running sum, both updated the same way as the window slides: add the entering value's contribution, remove the leaving value's contribution. A window has no duplicates exactly when the frequency map's size (its count of distinct values) equals k, letting the duplicate check become an O(1) size comparison instead of rebuilding a set from scratch.

Slide a window of size k across nums, maintaining both a running sum and a frequency map of values currently in the window. At every fully-formed window, check whether the frequency map has exactly k distinct keys; if so, the window has no duplicates, and its running sum is a valid candidate for the answer.

---

## 9. Optimized Solution

Maintain a running sum and a frequency map together, both updated incrementally as the window slides one position at a time.

### Dry run for nums = [1, 5, 4, 2, 9, 9, 9], k = 3

| Window (indices) | Sum | Distinct count | Valid? | Why |
|---|---|---|---|---|
| [0,1,2] = 1,5,4 | 10 | 3 | Yes | All three values are distinct, matching window size 3 |
| [1,2,3] = 5,4,2 | 11 | 3 | Yes | All three values are distinct |
| [2,3,4] = 4,2,9 | 15 | 3 | Yes | All three values are distinct, the new best sum |
| [3,4,5] = 2,9,9 | 20 | 2 | No | The value 9 appears twice, so only 2 distinct values exist, not 3 |
| [4,5,6] = 9,9,9 | 27 | 1 | No | Only 1 distinct value (9) exists in this window |

**python**

```python
def maximum_subarray_sum(nums, k):
    freq = {}
    window_sum = 0
    best = 0
    for i, num in enumerate(nums):
        window_sum += num
        freq[num] = freq.get(num, 0) + 1
        if i >= k:
            leaving = nums[i - k]
            window_sum -= leaving
            freq[leaving] -= 1
            if freq[leaving] == 0:
                del freq[leaving]                                          # stop tracking a value once it's no longer in the window
        if i >= k - 1 and len(freq) == k:                                   # window is full size AND every value in it is distinct
            best = max(best, window_sum)
    return best


if __name__ == "__main__":
    print(maximum_subarray_sum([1, 5, 4, 2, 9, 9, 9], 3))
```

**java**

```java
import java.util.*;

public class Main {
    long maximumSubarraySum(int[] nums, int k) {
        Map<Integer, Integer> freq = new HashMap<>();
        long windowSum = 0;
        long best = 0;
        for (int i = 0; i < nums.length; i++) {
            windowSum += nums[i];
            freq.merge(nums[i], 1, Integer::sum);
            if (i >= k) {
                int leaving = nums[i - k];
                windowSum -= leaving;
                freq.merge(leaving, -1, Integer::sum);
                if (freq.get(leaving) == 0) freq.remove(leaving);                  // stop tracking a value once it's no longer in the window
            }
            if (i >= k - 1 && freq.size() == k) {                                  // window is full size AND every value in it is distinct
                best = Math.max(best, windowSum);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maximumSubarraySum(new int[]{1, 5, 4, 2, 9, 9, 9}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long maximumSubarraySum(vector<int>& nums, int k) {
    unordered_map<int,int> freq;
    long long windowSum = 0;
    long long best = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        windowSum += nums[i];
        freq[nums[i]]++;
        if (i >= k) {
            int leaving = nums[i - k];
            windowSum -= leaving;
            freq[leaving]--;
            if (freq[leaving] == 0) freq.erase(leaving);                        // stop tracking a value once it's no longer in the window
        }
        if (i >= k - 1 && (int)freq.size() == k) {                              // window is full size AND every value in it is distinct
            best = max(best, windowSum);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 5, 4, 2, 9, 9, 9};
    cout << maximumSubarraySum(nums, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(k), for the frequency map, which holds at most k entries at any time.

### Why This Works

The running sum updates the same way as in any fixed-size sliding window: subtract the leaving value, add the entering value. The frequency map tracks exactly how many times each value currently appears within the window; its size (the number of distinct keys) can only ever be at most k, and it equals k precisely when every one of the k elements in the window is a different value, since duplicates would collapse two or more positions onto the same key.

| Case | Distinct count vs k | Meaning |
|---|---|---|
| Distinct count equals k | Every element in the window is unique | Window is valid, consider its sum |
| Distinct count is less than k | At least one value repeats within the window | Window is invalid, skip it |

### Code walkthrough

- The running sum and the frequency map are updated together, in lockstep, every time the window slides.
- A value is removed from the frequency map entirely once its count drops to zero, rather than left in the map with a zero count, since the map's SIZE (distinct count) is what the validity check relies on.
- The validity and sum checks only happen once the window has reached its full size of k elements (guarded by the index check), never on a partially-formed window.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rebuild a set per window) | O(n * k) | O(k) per window | Repeats almost all duplicate-detection work across overlapping neighboring windows |
| Optimized (incremental sum + frequency map) | O(n) | O(k) | A single pass; each new window's sum and validity computed in O(1) from the previous one |

---

## 11. Key Takeaways

This problem extends the basic fixed-size sliding window pattern by adding an incrementally-maintained frequency map, letting both the running sum and the duplicate-detection check update in O(1) per slide.

### Common mistakes

- Leaving a value in the frequency map with a count of 0 instead of removing it entirely, which would incorrectly inflate the distinct-count check.
- Checking window validity before the window has actually reached its full size of k elements, producing false positives on partially-formed windows.
- Rebuilding the frequency map from scratch on every slide instead of updating it incrementally, losing the O(n) time improvement.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Every length-k window has at least one duplicate | Correctly returns 0, since no window is ever valid |
| All elements in nums are already distinct | Every window is valid, and the answer is simply the maximum window sum |

### Interview tips

- Explicitly connect this back to the basic fixed-size sliding window pattern, describing the frequency map as an additional piece of incrementally-maintained state, not a fundamentally different technique.

> **If The Interviewer Says This, Think This**
> 
> "Find the best sum over every FIXED-size window, but only windows with NO duplicate elements count" points toward a fixed-size sliding window with an added frequency map tracking distinct-value counts.

### Interview Follow-up Questions

- How would this change if the window size k could vary, rather than being fixed? A variable-size sliding window would be needed, growing or shrinking based on both the target size and the duplicate condition.
- What if you needed the actual subarray, not just its sum? Track the best starting index alongside the best sum, updating both together whenever a new best valid window is found.
- How would you count the total number of valid (duplicate-free) length-k windows, rather than find the best sum? The same frequency map check applies, just incrementing a counter instead of tracking a maximum sum.

### Pattern Connections

- Directly extends the fixed-size sliding window sum technique from Maximum Average Subarray I, adding a frequency map for duplicate detection.
- The "frequency map whose size indicates validity" technique reappears in Subarrays with K Different Integers, applied there to variable-size windows instead of fixed-size ones.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(k) space.  
> Optimized (incremental sum + frequency map): O(n) time, O(k) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window with an incrementally-maintained frequency map for duplicate detection
- **Core Idea:** A window has no duplicates exactly when its frequency map's distinct-value count equals the window size k
- **Time:** O(n)
- **Space:** O(k)
- **Most Important Observation:** Both the running sum and the duplicate check can be maintained incrementally in lockstep as the window slides, avoiding any full window rebuild
- **Interview Difficulty:** Medium
- **One-line memory trick:** Slide the sum and the frequency map together; valid exactly when distinct count equals k

---

# Practice in the code editor

## Problem

You are given an integer array nums and an integer k. Find the maximum subarray sum of all the subarrays of nums that meet the following conditions:
- The length of the subarray is k, and
- All the elements of the subarray are distinct.

Return the maximum subarray sum of all the subarrays that meet the conditions. If no subarray meets the conditions, return 0.

A subarray is a contiguous non-empty sequence of elements within an array.

Input format: the first line contains two integers n and k, the length of nums and the required subarray length. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the maximum sum of a length k subarray whose elements are all distinct, or 0 if there is no such subarray.

## Examples

**Example 1**

```
Input:  nums = [1,5,4,2,9,9,9], k = 3
Output: 15
```

The subarrays of nums with length 3 are:
- [1,5,4] which meets the requirements and has a sum of 10.
- [5,4,2] which meets the requirements and has a sum of 11.
- [4,2,9] which meets the requirements and has a sum of 15.
- [2,9,9] which does not meet the requirements because the element 9 is repeated.
- [9,9,9] which does not meet the requirements because the element 9 is repeated.
We return 15 because it is the maximum subarray sum of all the subarrays that meet the conditions.
**Example 2**

```
Input:  nums = [4,4,4], k = 3
Output: 0
```

The only subarray of length 3 is [4,4,4], which repeats the element 4, so it does not meet the conditions. No subarray qualifies, so the answer is 0.

## Constraints

- `1 <= k <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Maintain a running sum, updated the same way as any fixed-size sliding window.

</details>

<details><summary>Hint 2</summary>

Alongside the sum, maintain a frequency map of the values currently in the window, updated the same way as the sum: add the entering value, remove the leaving value once its count reaches 0.

</details>

<details><summary>Hint 3</summary>

A window has no duplicates exactly when the frequency map's number of distinct keys equals k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the maximum sum among length-k subarrays with no duplicate
    // elements, or 0 if none exist.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the maximum sum among length-k subarrays with no duplicate
        // elements, or 0 if none exist.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum sum among length-k subarrays with no duplicate
    # elements, or 0 if none exist.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum sum among length-k subarrays with no duplicate
// elements, or 0 if none exist.

```

## Sample test cases

**Test 1**

Input:

```
7 3
1 5 4 2 9 9 9
```

Expected output:

```
15
```
**Test 2**

Input:

```
3 3
4 4 4
```

Expected output:

```
0
```

