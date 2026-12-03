# Number of Sub-arrays of Size K and Average Greater than or Equal to Threshold

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: dividing to compute each window's average versus comparing raw sums against a precomputed scaled threshold.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-sub-arrays-of-size-k-and-average-greater-than-or-equal-to-threshold  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-sub-arrays-of-size-k-and-average-greater-than-or-equal-to-threshold

## 1. Problem Statement

Given an array of integers **arr** and two integers **k** and **threshold**, return the number of sub-arrays of size k whose average is greater than or equal to threshold.

![](../images/number-of-sub-arrays-of-size-k-and-average-greater-than-or-equal-to-threshold/1785005004462-917294574.png)

*Slide a window of size k, comparing its sum to threshold times k instead of dividing*

| Aspect | Detail |
|---|---|
| Input | An integer array arr, a window size k, and a threshold average |
| Output | The count of length-k subarrays whose average is at least threshold |
| Goal | Find this efficiently, avoiding both re-summing every window and unnecessary division |
| Constraints | 1 <= arr.length <= 10^5; 1 <= arr[i] <= 10^4; 1 <= k <= arr.length; 0 <= threshold <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every window is a FIXED size, k | A fixed-size sliding window, the same shape as Maximum Average Subarray I |
| The condition is about an AVERAGE, not a sum directly | Multiply the threshold by k once, turning an average comparison into a plain sum comparison, avoiding repeated division |
| Only a COUNT of qualifying windows is needed, not the windows themselves | Increment a counter immediately once a window is known to qualify, rather than storing every window |

---

## 3. Understand the Problem

Given an array arr and integers k and threshold, count how many length-k subarrays have an average value of at least threshold.

> **Analogy: Counting How Many Study Groups Meet a Passing Average**
> 
> Like grouping students into every possible group of k consecutive students (by roll number) and counting how many of those groups have an average score meeting a passing threshold, without recalculating each group's average from scratch.

![](../images/number-of-sub-arrays-of-size-k-and-average-greater-than-or-equal-to-threshold/1785005006385-186646645.png)

*Compare each group's total against a scaled passing threshold, instead of dividing to get an average*

---

## 4. Understand with Examples

### Example: arr = [2,2,2,2,5,5,5,8], k = 3, threshold = 4

| Step | Result | Why |
|---|---|---|
| Windows [2,5,5], [5,5,5], and [5,5,8] all average at least 4 | 3 qualifying windows | Each of these windows sums to at least 12 (4 times the window size 3) |
| Answer | 3 | Exactly 3 of the 6 possible length-3 windows meet the threshold |

### Example: arr = [1,1,1,1,1], k = 1, threshold = 0

With a window size of 1, every single element is its own average, and since every element is at least the threshold of 0, all 5 possible windows qualify.

### Edge case: threshold is 0

When threshold is 0, every window automatically qualifies, since all array values are given as positive, and any sum is therefore always at least 0.

---

## 5. How Should We Think?

Before dividing every window's sum by k to compute its average, notice that comparing an average to a threshold is mathematically identical to comparing the raw sum to a scaled version of that threshold.

> 💡 **Building the Intuition**
> 
> Observation 1: This is a fixed-size sliding window, the same shape as Maximum Average Subarray I, so the running sum can be updated incrementally as the window slides.  
>   
> Observation 2: The condition "average of the window is at least threshold" is equivalent to "sum of the window is at least threshold times k", since dividing both sides of an inequality by the same positive constant k does not change the direction of the comparison.  
>   
> Observation 3: Precompute the scaled target, threshold times k, once, outside the main loop, avoiding any repeated multiplication or division per window.  
>   
> Observation 4: At every fully-formed window, compare the running sum directly to this precomputed target, incrementing a counter whenever it qualifies.  
>   
> Turning an average-based condition into a scaled-sum-based condition avoids both floating-point division and any precision concerns, while still using the exact same fixed-size sliding window update as always.

This "multiply the threshold by k once, then compare raw sums" trick is broadly useful whenever a problem's condition is phrased in terms of an average.

---

## 6. Brute Force Solution

For every possible window, sum its elements directly, divide by k to get the average, and compare it to threshold.

### Step by step algorithm

- Loop over every valid starting position for a length-k window.
- For each window, sum all k elements directly, divide by k, and count it if the resulting average is at least threshold.

**python**

```python
def num_of_subarrays(arr, k, threshold):
    n = len(arr)
    count = 0
    for start in range(n - k + 1):
        window_sum = sum(arr[start:start + k])                          # re-add every element of this window from scratch
        if window_sum / k >= threshold:
            count += 1
    return count


if __name__ == "__main__":
    print(num_of_subarrays([2, 2, 2, 2, 5, 5, 5, 8], 3, 4))
```

**java**

```java
import java.util.*;

public class Main {
    int numOfSubarrays(int[] arr, int k, int threshold) {
        int n = arr.length;
        int count = 0;
        for (int start = 0; start <= n - k; start++) {
            long windowSum = 0;
            for (int i = start; i < start + k; i++) {
                windowSum += arr[i];                                             // re-add every element of this window from scratch
            }
            if ((double) windowSum / k >= threshold) {
                count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numOfSubarrays(new int[]{2, 2, 2, 2, 5, 5, 5, 8}, 3, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numOfSubarrays(vector<int>& arr, int k, int threshold) {
    int n = (int)arr.size();
    int count = 0;
    for (int start = 0; start <= n - k; start++) {
        long long windowSum = 0;
        for (int i = start; i < start + k; i++) {
            windowSum += arr[i];                                               // re-add every element of this window from scratch
        }
        if ((double)windowSum / k >= threshold) {
            count++;
        }
    }
    return count;
}

int main() {
    vector<int> arr = {2, 2, 2, 2, 5, 5, 5, 8};
    cout << numOfSubarrays(arr, 3, 4) << endl;
    return 0;
}
```

### Why the code is written this way

- The window's sum is computed fully within its own inner loop, then divided by k only once, right before the comparison.
- The division uses floating-point arithmetic, since the average itself may not be a whole number, even though every input value is an integer.
- count only increments when the computed average meets or exceeds threshold, matching the "at least" wording of the problem.

---

## 7. Analyze the Brute Force

Every window's true average is computed directly, so every qualifying window is correctly counted.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since each of the roughly n windows re-sums k elements.  
> **Space:** O(1) extra.

**Limitation:** re-summing k elements for every one of the roughly n windows repeats almost all of the same additions across neighboring windows, and computing a floating-point division for every single window is unnecessary extra work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force redoes nearly identical summing work for every window, and also performs an unnecessary division for every single one. Instead, maintain a running sum updated incrementally as the window slides, exactly like any fixed-size sliding window. Additionally, precompute threshold times k once, and compare the raw running sum directly against this scaled target, entirely avoiding both repeated re-summing and repeated division.

Precompute target = threshold * k once. Maintain a running sum, growing it by adding each new element and shrinking it once the window exceeds size k. The instant the window reaches its full size, compare its raw sum directly to target, counting it if the sum is at least target.

---

## 9. Optimized Solution

Maintain a running window sum, comparing it directly against a precomputed scaled target instead of dividing.

### Dry run for arr = [2,2,2,2,5,5,5,8], k = 3, threshold = 4 (target = 12)

| Window | Sum | Qualifies? | Why |
|---|---|---|---|
| [2,2,2] | 6 | No | 6 is below the target of 12 |
| [2,2,2] | 6 | No | Still below the target of 12 |
| [2,2,5] | 9 | No | Still below the target of 12 |
| [2,5,5] | 12 | Yes | 12 meets the target of 12 exactly |
| [5,5,5] | 15 | Yes | 15 exceeds the target of 12 |
| [5,5,8] | 18 | Yes | 18 exceeds the target of 12 |

**python**

```python
def num_of_subarrays(arr, k, threshold):
    target = threshold * k                                              # compare against a scaled sum, avoiding division entirely
    window_sum = 0
    count = 0
    for i, num in enumerate(arr):
        window_sum += num                                                # grow the window from the right
        if i >= k:
            window_sum -= arr[i - k]                                       # shrink from the left once the window exceeds size k
        if i >= k - 1 and window_sum >= target:                            # only check once the window has reached its full size
            count += 1
    return count


if __name__ == "__main__":
    print(num_of_subarrays([2, 2, 2, 2, 5, 5, 5, 8], 3, 4))
```

**java**

```java
import java.util.*;

public class Main {
    int numOfSubarrays(int[] arr, int k, int threshold) {
        long target = (long) threshold * k;                                     // compare against a scaled sum, avoiding division entirely
        long windowSum = 0;
        int count = 0;
        for (int i = 0; i < arr.length; i++) {
            windowSum += arr[i];                                                  // grow the window from the right
            if (i >= k) windowSum -= arr[i - k];                                    // shrink from the left once the window exceeds size k
            if (i >= k - 1 && windowSum >= target) {                                // only check once the window has reached its full size
                count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numOfSubarrays(new int[]{2, 2, 2, 2, 5, 5, 5, 8}, 3, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numOfSubarrays(vector<int>& arr, int k, int threshold) {
    long long target = (long long)threshold * k;                              // compare against a scaled sum, avoiding division entirely
    long long windowSum = 0;
    int count = 0;
    for (int i = 0; i < (int)arr.size(); i++) {
        windowSum += arr[i];                                                    // grow the window from the right
        if (i >= k) windowSum -= arr[i - k];                                      // shrink from the left once the window exceeds size k
        if (i >= k - 1 && windowSum >= target) {                                  // only check once the window has reached its full size
            count++;
        }
    }
    return count;
}

int main() {
    vector<int> arr = {2, 2, 2, 2, 5, 5, 5, 8};
    cout << numOfSubarrays(arr, 3, 4) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1) extra.

### Why This Works

An average of at least threshold means sum / k is at least threshold; multiplying both sides of that inequality by the positive constant k gives the equivalent condition sum is at least threshold * k. Since k is always positive, this multiplication never flips the direction of the inequality, so comparing the raw sum to the precomputed target produces exactly the same qualifying windows as computing and comparing the true average would, without ever performing a division.

| Comparison form | Equivalent to |
|---|---|
| sum / k >= threshold | sum >= threshold * k (since k > 0) |

### Code walkthrough

- target is computed exactly once, before the main loop begins, rather than being recomputed for every window.
- The running sum updates the same way as any fixed-size sliding window: add the entering element, subtract the leaving element once the window exceeds size k.
- The qualifying check compares the raw sum directly to target, entirely avoiding floating-point division inside the loop.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (re-sum and divide per window) | O(n * k) | O(1) extra | Repeats additions across overlapping windows and performs unnecessary division |
| Optimized (sliding sum + scaled target) | O(n) | O(1) extra | A single pass; comparison is a plain integer comparison, no division at all |

---

## 11. Key Takeaways

Whenever a problem's condition is phrased as an average compared to some threshold, multiplying the threshold by the window size once turns it into a plain sum comparison, avoiding both repeated division and any floating-point precision concerns.

### Common mistakes

- Computing and comparing a floating-point average for every window instead of precomputing a single scaled integer target.
- Forgetting that the comparison direction only stays the same when multiplying by a POSITIVE k; this is always safe here since k is always at least 1, but is worth being deliberate about in general.
- Checking the qualifying condition before the window has actually reached its full size of k elements.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| threshold is 0 | Since every array value is positive, every window automatically qualifies |
| k equals the length of arr | There is only one window, the entire array, checked exactly once |

### Interview tips

- Explicitly mention the "multiply the threshold by k to avoid division" trick out loud, since it is a small but important detail that shows careful attention to numeric precision.

> **If The Interviewer Says This, Think This**
> 
> "Count FIXED-size windows whose AVERAGE meets some threshold" points toward a fixed-size sliding window sum, compared against threshold times k instead of computing a true average.

### Interview Follow-up Questions

- How would this change if the window size k could vary between queries on the same array? Each distinct k would need its own sliding window pass, since a different window size groups elements differently.
- What if the threshold itself could be a non-integer value? The scaled target (threshold times k) might then also be non-integer, in which case a small tolerance for floating-point comparison, or working in a scaled integer representation, would be needed.
- How would you find the single BEST-averaging window, rather than counting how many meet a threshold? Track the maximum running sum seen, the same way Maximum Average Subarray I does, instead of counting qualifying windows.

### Pattern Connections

- Directly reuses the fixed-size sliding window sum technique from Maximum Average Subarray I and Diet Plan Performance, adding the "scale the threshold to avoid division" trick on top.
- The "turn an average condition into a scaled-sum condition" trick is broadly reusable in any problem phrased in terms of an average rather than a raw sum.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(1) space.  
> Optimized (sliding sum + scaled target): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window sum, compared against a precomputed scaled threshold instead of a true average
- **Core Idea:** "Average at least threshold" is equivalent to "sum at least threshold times k", avoiding division entirely
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Multiplying threshold by k once turns every window's average check into a plain, precision-safe sum comparison
- **Interview Difficulty:** Easy
- **One-line memory trick:** Scale the threshold by k once, then just compare raw sums

---

# Practice in the code editor

## Problem

Given an array of integers arr and two integers k and threshold, return the number of sub-arrays of size k and average greater than or equal to threshold.

A sub-array is a contiguous, non-empty part of arr. There are exactly n - k + 1 sub-arrays of size k (one starting at each index 0 through n - k), and each of them is counted separately, even if two of them contain the same values.

The average of a sub-array is the sum of its k elements divided by k, taken exactly and not rounded. So a sub-array qualifies exactly when its sum is at least k * threshold. An average exactly equal to threshold counts.

Input format: The first line contains three integers n, k and threshold, where n is the length of arr. The second line contains n space-separated integers, the elements of arr.

Output format: Print a single integer, the number of sub-arrays of size k whose average is greater than or equal to threshold.

## Examples

**Example 1**

```
Input:  arr = [2,2,2,2,5,5,5,8], k = 3, threshold = 4
Output: 3
```

Sub-arrays [2,5,5], [5,5,5] and [5,5,8] have averages 4, 5 and 6 respectively. All other sub-arrays of size 3 ([2,2,2], [2,2,2] and [2,2,5]) have averages less than 4 (the threshold).
**Example 2**

```
Input:  arr = [1,1,1,1,1], k = 1, threshold = 0
Output: 5
```

With k = 1 every single element is its own sub-array. Each has average 1, which is at least 0, so all 5 sub-arrays count.

## Constraints

- `1 <= arr.length <= 10^5`
- `1 <= arr[i] <= 10^4`
- `1 <= k <= arr.length`
- `0 <= threshold <= 10^4`

## Hints

<details><summary>Hint 1</summary>

An average of at least threshold is the same as a sum of at least threshold times k, avoiding division entirely.

</details>

<details><summary>Hint 2</summary>

Maintain a running sum for a window of size k, updated the same way as any fixed-size sliding window.

</details>

<details><summary>Hint 3</summary>

The instant a window reaches its full size, compare its raw sum to the precomputed target (threshold times k), counting it if it qualifies.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k, threshold;
    cin >> n >> k >> threshold;
    vector<long long> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the number of length-k subarrays whose average is at least
    // threshold.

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
        int threshold = sc.nextInt();
        long[] arr = new long[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextLong();

        // Write your solution here.
        // Print the number of length-k subarrays whose average is at least
        // threshold.
    }
}

```

**python**

```python
def main():
    n, k, threshold = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of length-k subarrays whose average is at least
    # threshold.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k, threshold] = data[0].split(/\s+/).map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of length-k subarrays whose average is at least
// threshold.

```

## Sample test cases

**Test 1**

Input:

```
8 3 4
2 2 2 2 5 5 5 8
```

Expected output:

```
3
```
**Test 2**

Input:

```
5 1 0
1 1 1 1 1
```

Expected output:

```
5
```

