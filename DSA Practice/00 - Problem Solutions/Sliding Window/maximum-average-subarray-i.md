# Maximum Average Subarray I

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: re-summing every fixed-size window versus sliding one running sum forward in O(1) per step.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-average-subarray-i  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-average-subarray-i

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, find a contiguous subarray of length exactly k that has the maximum average value, and return that average.

![](../images/maximum-average-subarray-i/1785002897912-379650799.png)

*Slide a fixed-size window across nums, tracking the maximum sum seen*

| Aspect | Detail |
|---|---|
| Input | An integer array nums and an integer k, the required subarray length |
| Output | The maximum average value among all length-k contiguous subarrays |
| Goal | Find this efficiently, without recomputing every window's sum from scratch |
| Constraints | 1 <= k <= nums.length <= 10^5; -10^4 <= nums[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The subarray length is FIXED at exactly k | A fixed-size sliding window, not a variable-size one |
| Every window shares most of its elements with its neighbor | Update the running sum incrementally instead of re-summing each window |
| Only the MAXIMUM sum (or average) is needed, not every value | Track a single running best value alongside the sliding sum |

---

## 3. Understand the Problem

Given an integer array nums and an integer k, find a contiguous subarray of length exactly k that has the maximum average value, and return that average.

> **Analogy: A Rolling Average of Your Last k Exam Scores**
> 
> Like tracking the average of your most recent k exam scores: when a new exam happens, you drop the oldest score and add the newest one, instead of re-averaging every score from the very beginning each time.

![](../images/maximum-average-subarray-i/1785002901229-892759647.png)

*Drop the oldest score, add the newest, and the rolling average updates instantly*

---

## 4. Understand with Examples

### Example: nums = [1, 12, -5, -6, 50, 3], k = 4

| Step | Result | Why |
|---|---|---|
| Windows of length 4: [1,12,-5,-6], [12,-5,-6,50], [-5,-6,50,3] | sums 2, 51, 42 | Every possible length-4 contiguous subarray is considered |
| Answer | 12.75 | The best window sums to 51, and 51 / 4 = 12.75 |

### Example: nums = [5], k = 1

With only one element and a window size of 1, the only possible average is the element itself, 5.0.

### Edge case: all negative numbers

When every element is negative, the maximum average is still well defined, it is simply the least negative window found, since some window must be chosen.

---

## 5. How Should We Think?

Before recomputing every window's sum from scratch, notice that neighboring windows of a FIXED size overlap almost entirely.

> 💡 **Building the Intuition**
> 
> Observation 1: A window of length k moving forward by one position loses exactly its leftmost element and gains exactly one new rightmost element; everything else stays identical.  
>   
> Observation 2: This means the new window's sum can be computed from the previous window's sum using just one subtraction and one addition, instead of re-adding all k elements.  
>   
> Observation 3: Build the very first window's sum once, directly, then slide forward one position at a time, updating the running sum incrementally.  
>   
> Observation 4: Track the maximum running sum seen across every window position, and divide by k only once at the very end to get the average.  
>   
> Whenever a problem asks about every FIXED-size contiguous window of an array, maintaining a running sum that updates in O(1) per slide, instead of recomputing from scratch, turns an O(n*k) approach into an O(n) one.

This "drop the oldest, add the newest" update is the core idea behind every fixed-size sliding window problem, and it directly motivates the optimized approach below.

---

## 6. Brute Force Solution

For every possible starting position, sum all k elements of that window directly, and track the best sum found.

### Step by step algorithm

- Loop over every valid starting position for a length-k window.
- For each starting position, sum all k elements of that window directly, then compare against the best sum found so far.

**python**

```python
def find_max_average(nums, k):
    n = len(nums)
    max_sum = float("-inf")
    for start in range(n - k + 1):
        window_sum = 0
        for i in range(start, start + k):
            window_sum += nums[i]                                       # re-add every element of this window from scratch
        max_sum = max(max_sum, window_sum)
    return max_sum / k


if __name__ == "__main__":
    print(f"{find_max_average([1, 12, -5, -6, 50, 3], 4):.5f}")
```

**java**

```java
import java.util.*;

public class Main {
    double findMaxAverage(int[] nums, int k) {
        int n = nums.length;
        double maxSum = Double.NEGATIVE_INFINITY;
        for (int start = 0; start <= n - k; start++) {
            double windowSum = 0;
            for (int i = start; i < start + k; i++) {
                windowSum += nums[i];                                          // re-add every element of this window from scratch
            }
            maxSum = Math.max(maxSum, windowSum);
        }
        return maxSum / k;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.printf("%.5f%n", solution.findMaxAverage(new int[]{1, 12, -5, -6, 50, 3}, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double findMaxAverage(vector<int>& nums, int k) {
    int n = (int)nums.size();
    double maxSum = -1e18;
    for (int start = 0; start <= n - k; start++) {
        double windowSum = 0;
        for (int i = start; i < start + k; i++) {
            windowSum += nums[i];                                          // re-add every element of this window from scratch
        }
        maxSum = max(maxSum, windowSum);
    }
    return maxSum / k;
}

int main() {
    vector<int> nums = {1, 12, -5, -6, 50, 3};
    cout << fixed << setprecision(5) << findMaxAverage(nums, 4) << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop always sums exactly k elements starting from the current position, directly matching the problem's fixed window length.
- The division by k happens only once, at the very end, after the best SUM (not average) has already been found, avoiding repeated floating-point division inside the loops.
- maxSum starts at negative infinity so that even an all-negative array correctly updates it on the very first window.

---

## 7. Analyze the Brute Force

Every window's true sum is computed directly, so the correct maximum average is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since each of the roughly n windows re-sums k elements.  
> **Space:** O(1) extra.

**Limitation:** re-summing k elements for every one of the roughly n windows repeats almost all of the same additions across neighboring windows, since they share k-1 elements.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force redoes nearly identical work for every window, since sliding forward by one position only changes two elements: the one leaving on the left and the one entering on the right. Instead of re-summing all k elements every time, compute the first window's sum once, then update it incrementally for every subsequent window using a single subtraction and a single addition. This turns O(n * k) work into O(n) work overall.

Compute the sum of the first k elements directly, once. Then, for each subsequent position, subtract the element leaving the window and add the element entering it, updating the running sum in O(1). Track the maximum running sum seen, and divide by k at the very end.

---

## 9. Optimized Solution

Maintain a running window sum, updated incrementally as the window slides one position at a time.

### Dry run for nums = [1, 12, -5, -6, 50, 3], k = 4

| Step | Window sum | Why |
|---|---|---|
| Initial window [1,12,-5,-6] | 2 | Sum of the first k=4 elements, computed directly once |
| Slide to [12,-5,-6,50] | 2 - 1 + 50 = 51 | Remove the leaving element (1), add the entering element (50) |
| Slide to [-5,-6,50,3] | 51 - 12 + 3 = 42 | Remove the leaving element (12), add the entering element (3) |
| Best window sum | 51 | The second window has the largest sum among all three |
| Answer | 51 / 4 = 12.75 | Divide the best sum by k exactly once, at the end |

**python**

```python
def find_max_average(nums, k):
    window_sum = sum(nums[:k])                                        # sum of the very first window, built once
    max_sum = window_sum
    for i in range(k, len(nums)):
        window_sum += nums[i] - nums[i - k]                              # add the entering element, remove the one leaving
        max_sum = max(max_sum, window_sum)
    return max_sum / k


if __name__ == "__main__":
    print(f"{find_max_average([1, 12, -5, -6, 50, 3], 4):.5f}")
```

**java**

```java
import java.util.*;

public class Main {
    double findMaxAverage(int[] nums, int k) {
        long windowSum = 0;
        for (int i = 0; i < k; i++) windowSum += nums[i];                      // sum of the very first window, built once
        long maxSum = windowSum;
        for (int i = k; i < nums.length; i++) {
            windowSum += nums[i] - nums[i - k];                                  // add the entering element, remove the one leaving
            maxSum = Math.max(maxSum, windowSum);
        }
        return (double) maxSum / k;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.printf("%.5f%n", solution.findMaxAverage(new int[]{1, 12, -5, -6, 50, 3}, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double findMaxAverage(vector<int>& nums, int k) {
    long long windowSum = 0;
    for (int i = 0; i < k; i++) windowSum += nums[i];                        // sum of the very first window, built once
    long long maxSum = windowSum;
    for (int i = k; i < (int)nums.size(); i++) {
        windowSum += nums[i] - nums[i - k];                                    // add the entering element, remove the one leaving
        maxSum = max(maxSum, windowSum);
    }
    return (double)maxSum / k;
}

int main() {
    vector<int> nums = {1, 12, -5, -6, 50, 3};
    cout << fixed << setprecision(5) << findMaxAverage(nums, 4) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1) extra.

### Why This Works

Two consecutive length-k windows differ by exactly one element on each side: the window sliding forward loses its leftmost element and gains one new rightmost element, while every element in between is shared by both windows. Subtracting the leaving element and adding the entering element therefore produces the exact same result as summing the new window directly, without ever re-touching the k-2 shared elements.

| Case | What happens |
|---|---|
| Sliding forward by one position | Subtract nums[i - k], add nums[i], where i is the new rightmost index |
| The very first window | No sliding has happened yet, so it is summed directly once as the starting point |

### Code walkthrough

- The first window's sum is computed directly, in its own short loop, since there is no previous window to slide from yet.
- Every subsequent window's sum is derived from the previous one using exactly one subtraction and one addition, keeping each update at O(1).
- The division by k is deferred until after the best SUM has been found, avoiding unnecessary floating-point operations inside the main loop.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (re-sum every window) | O(n * k) | O(1) extra | Repeats almost all additions across overlapping neighboring windows |
| Optimized (sliding window sum) | O(n) | O(1) extra | A single pass; each new window computed in O(1) from the previous one |

---

## 11. Key Takeaways

Whenever a problem needs a value (sum, average, max, etc.) over every fixed-size window of an array, maintaining a running result that updates in O(1) per slide is almost always possible, and turns an O(n*k) brute force into an O(n) solution.

### Common mistakes

- Dividing by k inside the loop on every window instead of once at the end, which is both wasteful and can introduce unnecessary floating-point rounding earlier than needed.
- Forgetting to initialize the running best sum to negative infinity (or the first window's own sum), which could silently produce a wrong answer if the array contains only negative numbers.
- Off-by-one errors in the subtract/add indices when sliding the window, such as subtracting nums[i - k + 1] instead of nums[i - k].

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equals nums.length | There is only one possible window, the entire array, so the answer is simply its own average |
| All elements are negative | The maximum average is still correctly found, as the least negative window |

### Interview tips

- Explicitly mention the "drop the oldest, add the newest" update out loud, since recognizing this is the entire insight behind every fixed-size sliding window problem.

> **If The Interviewer Says This, Think This**
> 
> "Find the best sum, average, or count over every window of a FIXED size k" points toward a fixed-size sliding window: build the first window directly, then slide by subtracting the leaving element and adding the entering one.

### Interview Follow-up Questions

- How would this change if the window size were variable instead of fixed? A variable-size sliding window would be needed instead, growing and shrinking based on some condition rather than always staying exactly k elements wide.
- What if you needed the k windows with the highest averages, not just the single best one? A min-heap of size k could track the top k running sums seen so far, instead of a single running maximum.
- How would you handle this if nums were streamed one element at a time, rather than given as a complete array upfront? The same sliding window update still works incrementally, needing only the last k elements in a queue-like buffer.

### Pattern Connections

- The same fixed-size sliding window update reappears in problems like Maximum Number of Vowels in a Substring of Given Length and Substrings of Size Three with Distinct Characters, both elsewhere in this category.
- Contrasts directly with variable-size sliding window problems (like Minimum Size Subarray Sum), where the window's length itself changes based on a condition, rather than staying fixed.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(1) space.  
> Optimized (sliding window sum): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window, sliding by subtracting the leaving element and adding the entering one
- **Core Idea:** Two consecutive length-k windows share k-1 elements, so the new window's sum can be derived from the previous one in O(1)
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** A window sliding forward by one position only changes at its two edges, letting the running sum update incrementally instead of being recomputed
- **Interview Difficulty:** Easy
- **One-line memory trick:** Drop the oldest, add the newest, keep the best

---

# Practice in the code editor

## Problem

You are given an integer array nums consisting of n elements, and an integer k.

Find a contiguous subarray whose length is equal to k that has the maximum average value and return this value.

The average of a subarray is the sum of its elements divided by its length k. Only subarrays of length exactly k are considered, and there are n - k + 1 of them. Elements can be negative, so the maximum average can be negative too.

Input format: The first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: Print the maximum average rounded to exactly 5 digits after the decimal point, for example 12.75000 or -3.00000.

## Examples

**Example 1**

```
Input:  nums = [1,12,-5,-6,50,3], k = 4
Output: 12.75000
```

The windows of length 4 have sums 2, 51 and 42. The best is [12,-5,-6,50], and its average is (12 - 5 - 6 + 50) / 4 = 51 / 4 = 12.75.
**Example 2**

```
Input:  nums = [5], k = 1
Output: 5.00000
```

The only subarray is [5], so the average is 5.

## Constraints

- `n == nums.length`
- `1 <= k <= n <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Compute the sum of the very first window of size k directly.

</details>

<details><summary>Hint 2</summary>

Slide the window forward one position at a time: subtract the element leaving the window and add the element entering it, updating the running sum in O(1) instead of re-summing k elements.

</details>

<details><summary>Hint 3</summary>

Track the maximum running sum seen across every window position, and divide by k only once, at the very end.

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
    // Print the maximum average of any length-k contiguous subarray,
    // formatted to exactly 5 decimal places.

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
        // Print the maximum average of any length-k contiguous subarray,
        // formatted to exactly 5 decimal places.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum average of any length-k contiguous subarray,
    # formatted to exactly 5 decimal places.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum average of any length-k contiguous subarray,
// formatted to exactly 5 decimal places.

```

## Sample test cases

**Test 1**

Input:

```
6 4
1 12 -5 -6 50 3
```

Expected output:

```
12.75000
```
**Test 2**

Input:

```
1 1
5
```

Expected output:

```
5.00000
```

