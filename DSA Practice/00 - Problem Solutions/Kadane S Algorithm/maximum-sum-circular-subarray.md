# Maximum Sum Circular Subarray

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: modulo-indexed circular summation versus dual Kadane's passes combined via the total-minus-minimum reframing.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-sum-circular-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-sum-circular-subarray

## 1. Problem Statement

Given a CIRCULAR integer array **nums** (the end connects back to the start), return the maximum possible sum of a non-empty subarray, where the subarray may wrap around from the end of the array back to the beginning.

![](../images/maximum-sum-circular-subarray/1785011342059-602146598.png)

*The answer is either the best ordinary subarray, or the total minus the worst excluded middle stretch*

| Aspect | Detail |
|---|---|
| Input | A circular integer array nums (may contain negative numbers) |
| Output | The maximum sum achievable by a non-empty subarray, allowing wraparound from the end back to the start |
| Goal | Find this in a single linear pass, without physically simulating the circular wraparound for every possible subarray |
| Constraints | 1 <= nums.length <= 3 * 10^4; -3 * 10^4 <= nums[i] <= 3 * 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| This is Maximum Subarray, but the array is CIRCULAR | A wrapping subarray is exactly "everything except some contiguous, non-wrapping middle stretch" |
| Maximizing a wrapping subarray's sum is the same as minimizing what's excluded | Run standard Kadane's Algorithm TWICE: once for the maximum subarray sum, once (mirrored) for the minimum subarray sum |
| A degenerate case exists where "excluding everything" isn't a valid non-empty subarray | If every element is negative, the answer must be the ordinary (non-wrapping) maximum, since wrapping around to include everything would otherwise incorrectly appear optimal |

---

## 3. Understand the Problem

Given a circular array nums, find the maximum sum of a non-empty subarray, where a subarray is allowed to wrap around from the end of the array back to the beginning.

> **Analogy: Picking the Best Arc Around a Circular Track of Numbered Signs**
> 
> Like walking around a circular track lined with signs bearing positive and negative point values, and wanting to collect the highest possible total by walking along any single continuous arc (which might pass through the starting/finish line). Either the best arc never crosses the finish line at all (an ordinary stretch), or it does cross it, which is equivalent to taking every sign on the track EXCEPT for some single non-wrapping stretch in the middle; minimizing that excluded middle stretch maximizes the wrapping arc's total.

![](../images/maximum-sum-circular-subarray/1785011343790-492558489.png)

*Kadane's twice: once directly for the best stretch, once mirrored to find the worst stretch to exclude*

---

## 4. Understand with Examples

### Example: nums = [1,-2,3,-2]

| Step | Result | Why |
|---|---|---|
| Best non-wrapping subarray: [3] alone, sum 3. Best wrapping subarray: total (0) minus the worst middle ([-2] alone, sum -2) = 0 - (-2) = 2 | Non-wrap: 3, wrap: 2 | The non-wrapping option wins here |
| Answer | 3 | The subarray [3] achieves the highest possible sum, and wrapping around doesn't improve on it |

### Example: nums = [5,-3,5]

| Step | Result | Why |
|---|---|---|
| Best non-wrapping subarray: [5,-3,5] (the whole array), sum 7. Best wrapping subarray: total (7) minus the worst middle ([-3] alone, sum -3) = 7 - (-3) = 10 | Non-wrap: 7, wrap: 10 | The wrapping option, taking both 5s while excluding only the -3, wins here |
| Answer | 10 | Wrapping from the last 5 around to the first 5 (excluding just the middle -3) achieves the highest sum |

### Edge case: nums = [-3,-2,-3] (all negative)

When every element is negative, the "total minus minimum subarray" formula would incorrectly suggest excluding the entire array (leaving an empty, invalid subarray) as optimal. In this case, the correct answer is simply the best (least negative) ordinary subarray, found directly via standard Kadane's Algorithm without ever considering the wrap.

---

## 5. How Should We Think?

Before trying to simulate wraparound directly for every possible subarray, notice that any wrapping subarray has an exact non-wrapping complement.

> 💡 **Building the Intuition**
> 
> Observation 1: A subarray either wraps around the circular boundary or it doesn't. Non-wrapping subarrays are found exactly by standard Kadane's Algorithm, applied directly to nums.  
>   
> Observation 2: A WRAPPING subarray, when viewed the other way, is exactly "the entire array, except for some contiguous, non-wrapping middle stretch that got excluded".  
>   
> Observation 3: Since the total sum of nums is fixed, maximizing a wrapping subarray's sum is equivalent to MINIMIZING the excluded middle stretch's sum; this minimum is found by a second, mirrored Kadane's pass (tracking a running minimum instead of maximum).  
>   
> Observation 4: The final answer is the larger of (the best non-wrapping subarray) and (total sum minus the minimum subarray sum) -- EXCEPT when every element is negative, in which case the minimum subarray sum equals the total itself, which would incorrectly suggest an empty (invalid) wrapping subarray; in that specific case, only the non-wrapping answer is valid.  
>   
> Recognizing that a wrapping subarray is the complement of some ordinary "excluded middle" subarray reduces an apparently new circular problem to two familiar Kadane's passes plus one careful edge case.

This is dual Kadane's Algorithm (as in Maximum Absolute Sum of Any Subarray) combined with the total-minus-minimum reframing (as in Maximum Points You Can Obtain from Cards), plus one specific degenerate case requiring careful handling.

---

## 6. Brute Force Solution

For every possible starting position and every possible length (up to the full array length), sum the corresponding circular stretch directly using modulo arithmetic.

### Step by step algorithm

- For every possible starting index, and every possible length from 1 up to the full array length, sum the elements at that stretch, wrapping around via modulo indexing.
- Track the maximum sum found across every starting index and length.

**python**

```python
def max_subarray_sum_circular(nums):
    n = len(nums)
    best = nums[0]
    for start in range(n):
        total = 0
        for count in range(1, n + 1):                                     # try every possible length, wrapping around with modulo
            idx = (start + count - 1) % n
            total += nums[idx]
            best = max(best, total)
    return best


if __name__ == "__main__":
    print(max_subarray_sum_circular([5, -3, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSubarraySumCircular(int[] nums) {
        int n = nums.length;
        int best = nums[0];
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int count = 1; count <= n; count++) {                          // try every possible length, wrapping around with modulo
                int idx = (start + count - 1) % n;
                total += nums[idx];
                best = Math.max(best, total);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSubarraySumCircular(new int[]{5, -3, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubarraySumCircular(vector<int>& nums) {
    int n = (int)nums.size();
    int best = nums[0];
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int count = 1; count <= n; count++) {                            // try every possible length, wrapping around with modulo
            int idx = (start + count - 1) % n;
            total += nums[idx];
            best = max(best, total);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {5, -3, 5};
    cout << maxSubarraySumCircular(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Modulo indexing ((start + count - 1) % n) directly implements the circular wraparound for any starting position and length.
- Every length from 1 to n is tried explicitly, since the best wrapping subarray could be almost the entire circular array.
- best only ever increases, tracking the highest sum found across every possible circular stretch.

---

## 7. Analyze the Brute Force

Every possible circular stretch is checked directly via modulo-wrapped summation, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions sums up to n possible lengths.  
> **Space:** O(1) extra.

**Limitation:** summing from scratch for every (start, length) pair ignores that both the best non-wrapping subarray and the best wrapping subarray (via its excluded-middle complement) can each be found independently in a single Kadane's-style linear pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every circular stretch directly with modulo indexing. Instead, run two Kadane's-style passes over the ordinary (non-circular) array simultaneously: one tracking the maximum subarray sum (curMax/maxSum, standard Kadane's), and one tracking the minimum subarray sum (curMin/minSum, mirrored Kadane's), while also accumulating the total sum. The final answer is the larger of maxSum and (total - minSum), except when maxSum itself is negative (meaning every element is negative), in which case only maxSum is valid, since wrapping would otherwise imply an empty subarray.

In a single pass, accumulate total, and simultaneously run standard Kadane's (curMax/maxSum) and mirrored Kadane's (curMin/minSum). After the pass, if maxSum is negative, return maxSum directly; otherwise return the maximum of maxSum and (total - minSum).

---

## 9. Optimized Solution

Run dual Kadane's passes (max and min) alongside a running total, then combine them with the wraparound-safety check.

### Dry run for nums = [5,-3,5]

| x | total | curMax = max(x, curMax+x) | maxSum | curMin = min(x, curMin+x) | minSum |
|---|---|---|---|---|---|
| 5 | 5 | max(5, 0+5=5) = 5 | 5 | min(5, 0+5=5) = 5 | 5 |
| -3 | 2 | max(-3, 5-3=2) = 2 | 5 | min(-3, 5-3=2) = -3 | -3 |
| 5 | 7 | max(5, 2+5=7) = 7 | 7 | min(5, -3+5=2) = 2 | -3 |

> **Combining the results**
> 
> maxSum = 7 (non-wrapping best, the whole array). total - minSum = 7 - (-3) = 10 (wrapping best, excluding just the middle -3). Since maxSum (7) is not negative, the answer is max(7, 10) = 10, matching the expected answer.

**python**

```python
def max_subarray_sum_circular(nums):
    total = 0
    cur_max = 0
    max_sum = float('-inf')                                                # best NON-wrapping subarray sum (standard Kadane's)
    cur_min = 0
    min_sum = float('inf')                                                 # worst (most negative) subarray sum, used to find the best WRAPPING subarray
    for x in nums:
        total += x
        cur_max = max(cur_max + x, x)
        max_sum = max(max_sum, cur_max)
        cur_min = min(cur_min + x, x)
        min_sum = min(min_sum, cur_min)
    if max_sum < 0:
        return max_sum                                                     # all elements negative: excluding everything isn't allowed, so don't wrap
    return max(max_sum, total - min_sum)                                   # best of: no wrap, or wrap (total minus the worst excluded middle)


if __name__ == "__main__":
    print(max_subarray_sum_circular([5, -3, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSubarraySumCircular(int[] nums) {
        int total = 0;
        int curMax = 0;
        int maxSum = Integer.MIN_VALUE;                                           // best NON-wrapping subarray sum (standard Kadane's)
        int curMin = 0;
        int minSum = Integer.MAX_VALUE;                                          // worst (most negative) subarray sum, used to find the best WRAPPING subarray
        for (int x : nums) {
            total += x;
            curMax = Math.max(curMax + x, x);
            maxSum = Math.max(maxSum, curMax);
            curMin = Math.min(curMin + x, x);
            minSum = Math.min(minSum, curMin);
        }
        if (maxSum < 0) return maxSum;                                            // all elements negative: excluding everything isn't allowed, so don't wrap
        return Math.max(maxSum, total - minSum);                                  // best of: no wrap, or wrap (total minus the worst excluded middle)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSubarraySumCircular(new int[]{5, -3, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubarraySumCircular(vector<int>& nums) {
    int total = 0;
    int curMax = 0;
    int maxSum = INT_MIN;                                                       // best NON-wrapping subarray sum (standard Kadane's)
    int curMin = 0;
    int minSum = INT_MAX;                                                      // worst (most negative) subarray sum, used to find the best WRAPPING subarray
    for (int x : nums) {
        total += x;
        curMax = max(curMax + x, x);
        maxSum = max(maxSum, curMax);
        curMin = min(curMin + x, x);
        minSum = min(minSum, curMin);
    }
    if (maxSum < 0) return maxSum;                                              // all elements negative: excluding everything isn't allowed, so don't wrap
    return max(maxSum, total - minSum);                                         // best of: no wrap, or wrap (total minus the worst excluded middle)
}

int main() {
    vector<int> nums = {5, -3, 5};
    cout << maxSubarraySumCircular(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass tracking total, maxSum, and minSum together, with O(1) work per element.  
> **Space:** O(1) extra.

### Why This Works

Every subarray is either entirely non-wrapping (found by standard Kadane's, giving maxSum) or wraps around, in which case it consists of exactly the elements NOT in some single non-wrapping "excluded middle" stretch; since the total is fixed, maximizing the wrapping subarray is the same as minimizing that excluded stretch, found by mirrored Kadane's (giving minSum). The one exception is when every element is negative: here, minSum equals the total itself (the "best" minimum is to exclude everything), which would make total - minSum equal 0, incorrectly suggesting an empty subarray is achievable; since an empty subarray isn't allowed, this case must fall back to maxSum directly.

| Case | What happens |
|---|---|
| maxSum < 0 (every element is negative) | Return maxSum directly; wrapping would otherwise incorrectly suggest excluding the entire array |
| maxSum >= 0 | Return the larger of maxSum (best non-wrapping) and total - minSum (best wrapping) |

### Code walkthrough

- curMax/maxSum and curMin/minSum are updated in the exact same single pass, using mirrored recurrences (max(x, cur+x) versus min(x, cur+x)).
- total is accumulated independently, simply summing every element as they're visited.
- The maxSum < 0 check must happen AFTER the full pass completes, since it depends on the final value of maxSum across the whole array.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (modulo-indexed circular summation) | O(n squared) | O(1) extra | Every possible circular stretch is summed directly from scratch |
| Optimized (dual Kadane's + total, with edge-case handling) | O(n) | O(1) extra | A single pass tracks the max, min, and total simultaneously |

---

## 11. Key Takeaways

This problem combines two previously-seen techniques: dual Kadane's passes (max and min, as in Maximum Absolute Sum of Any Subarray) and the total-minus-extremum reframing (as in Maximum Points You Can Obtain from Cards), plus one crucial degenerate case requiring careful handling.

### Common mistakes

- Forgetting the all-negative edge case entirely, which causes an incorrect answer of 0 (an invalid empty subarray) instead of the correct, least-negative single element.
- Using modulo-indexed circular simulation instead of recognizing the wrap = total-minus-excluded-middle reframing, leading to an unnecessarily complex or slow solution.
- Computing minSum with the wrong sign convention (e.g., trying to track -curMax instead of a properly mirrored curMin recurrence), leading to subtly incorrect results.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Every element in nums is negative | The answer is the single largest (least negative) element, found via maxSum alone |
| nums has only 1 element | The answer is that element itself, whether positive or negative |
| nums is entirely positive | The answer equals the sum of the entire array (both the non-wrapping and wrapping computations agree here) |

### Interview tips

- State the "wrapping subarray is the complement of some non-wrapping excluded stretch" reframing explicitly and early, since it's the single insight that unlocks the entire two-Kadane's-passes solution; then flag the all-negative edge case as a natural follow-up, showing you've fully reasoned through the approach's boundaries.

> **If The Interviewer Says This, Think This**
> 
> "Maximum subarray sum, but the array is CIRCULAR" points toward running Kadane's Algorithm twice (once for max, once mirrored for min), combined via total - minSum for the wrapping case, with careful handling for the all-negative edge case.

### Interview Follow-up Questions

- How would you also report the actual subarray (and whether it wraps)? Track tentative boundaries for both the max and min Kadane's passes, and reconstruct indices based on which of maxSum or total - minSum wins.
- What if the subarray were also required to have a bounded length? This would need a different technique entirely, likely a deque-based sliding window maximum over a bounded-length prefix-sum difference, since Kadane's recurrence alone doesn't track length.
- How does this generalize to "maximum circular subarray PRODUCT" instead of sum? Product introduces sign-flipping complications (a very negative product times another negative becomes very positive), requiring a substantially different dual max/min tracking approach even for the non-circular version.

### Pattern Connections

- Combines dual Kadane's Algorithm (as in Maximum Absolute Sum of Any Subarray) with the total-minus-extremum reframing (as in Maximum Points You Can Obtain from Cards), specifically adapted for circular wraparound.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (dual Kadane's + total, with edge-case handling): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Dual Kadane's Algorithm (max and min) combined with a running total, plus a special all-negative edge case
- **Core Idea:** A wrapping subarray is the complement of some non-wrapping excluded stretch; maximizing it means minimizing that excluded stretch
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** When every element is negative, total - minSum would incorrectly suggest an empty subarray, so the non-wrapping answer must be used directly in that case
- **Interview Difficulty:** Medium
- **One-line memory trick:** max(standard Kadane's, total - minimum subarray sum), unless everything is negative

---

# Practice in the code editor

## Problem

Given a circular integer array nums of length n, return the maximum possible sum of a non-empty subarray of nums.

A circular array means the end of the array connects to the beginning of the array. Formally, the next element of nums[i] is nums[(i + 1) % n] and the previous element of nums[i] is nums[(i - 1 + n) % n].

A subarray may only include each element of the fixed buffer nums at most once. Formally, for a subarray nums[i], nums[i + 1], ..., nums[j], there does not exist i <= k1, k2 <= j with k1 % n == k2 % n. So a subarray is either an ordinary contiguous block, or a block that runs to the end of the array and wraps around to continue from the start, but it can never be longer than n.

The subarray must be non-empty, so if every element is negative the answer is the largest single element.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the maximum sum of a non-empty circular subarray.

## Examples

**Example 1**

```
Input:  nums = [1,-2,3,-2]
Output: 3
```

The subarray [3] has the maximum sum 3. Wrapping around does not help because it would have to pass through a -2.
**Example 2**

```
Input:  nums = [5,-3,5]
Output: 10
```

The subarray [5,5] has the maximum sum 5 + 5 = 10. It starts at the last element and wraps around to the first element, skipping the -3.
**Example 3**

```
Input:  nums = [-3,-2,-3]
Output: -2
```

Every element is negative, so the best non-empty subarray is the single element [-2], with sum -2.

## Constraints

- `n == nums.length`
- `1 <= n <= 3 * 10^4`
- `-3 * 10^4 <= nums[i] <= 3 * 10^4`

## Hints

<details><summary>Hint 1</summary>

A wrapping subarray is exactly the complement of some non-wrapping 'excluded middle' stretch.

</details>

<details><summary>Hint 2</summary>

Run Kadane's Algorithm twice: once standard (tracking a maximum, for the non-wrapping case), once mirrored (tracking a minimum, to find the best excluded stretch for the wrapping case).

</details>

<details><summary>Hint 3</summary>

The answer is max(standard Kadane's result, total sum - minimum subarray sum), except when every element is negative, where only the standard result is valid (the empty-subarray case must be avoided).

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

    // Write your solution here.
    // Print the maximum possible sum of a non-empty subarray of the
    // circular array nums (wraparound from the end to the start allowed).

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

        // Write your solution here.
        // Print the maximum possible sum of a non-empty subarray of the
        // circular array nums (wraparound from the end to the start allowed).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum possible sum of a non-empty subarray of the
    # circular array nums (wraparound from the end to the start allowed).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum possible sum of a non-empty subarray of the
// circular array nums (wraparound from the end to the start allowed).

```

## Sample test cases

**Test 1**

Input:

```
4
1 -2 3 -2
```

Expected output:

```
3
```
**Test 2**

Input:

```
3
5 -3 5
```

Expected output:

```
10
```
**Test 3**

Input:

```
3
-3 -2 -3
```

Expected output:

```
-2
```

