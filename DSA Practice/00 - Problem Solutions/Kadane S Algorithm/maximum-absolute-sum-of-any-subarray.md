# Maximum Absolute Sum of Any Subarray

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: checking every subarray's absolute sum directly versus running Kadane's Algorithm twice, once mirrored for a minimum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-absolute-sum-of-any-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-absolute-sum-of-any-subarray

## 1. Problem Statement

Given an integer array **nums**, find the maximum possible ABSOLUTE VALUE of the sum of any contiguous subarray (the subarray may be empty, contributing a sum of 0).

![](../images/maximum-absolute-sum-of-any-subarray/1785010182098-44965136.png)

*Run Kadane's twice, once for the most positive sum and once for the most negative, then combine*

| Aspect | Detail |
|---|---|
| Input | An integer array nums (may contain negative numbers) |
| Output | The maximum absolute value achievable by the sum of any contiguous subarray (including the empty subarray, sum 0) |
| Goal | Find this in a single linear pass, without checking every possible subarray individually |
| Constraints | 1 <= nums.length <= 10^5; -10^4 <= nums[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the maximum ABSOLUTE value of a subarray sum | The best answer is either the most positive possible subarray sum, or the absolute value of the most negative possible subarray sum |
| "Most positive subarray sum" is exactly the standard Maximum Subarray problem | Reuse Kadane's Algorithm directly |
| "Most negative subarray sum" is the mirror-image problem | Run a second, mirrored Kadane's Algorithm, tracking a running MINIMUM instead of maximum |

---

## 3. Understand the Problem

Given an integer array nums, find the largest possible absolute value of the sum of any contiguous subarray (the empty subarray, contributing 0, is also allowed).

> **Analogy: The Biggest Swing, Up or Down**
> 
> Like tracking net elevation change along a trail and asking: what's the single biggest SWING achievable over any continuous stretch, whether that swing is the tallest climb or the deepest drop? Both directions matter equally, so the trail needs to be checked for its best climb and its worst drop separately, then whichever swing is bigger (in magnitude) wins.

![](../images/maximum-absolute-sum-of-any-subarray/1785010183975-993202294.png)

*The answer is whichever of the two Kadane's runs (max-sum or min-sum) has the larger magnitude*

---

## 4. Understand with Examples

### Example: nums = [1,-3,2,3,-4]

| Step | Result | Why |
|---|---|---|
| Best positive subarray: [2,3] sums to 5. Best negative subarray: [-4] alone sums to -4 | Best positive: 5, best negative magnitude: 4 | The largest magnitude between the two extremes is 5, from the positive side |
| Answer | 5 | The subarray [2,3] achieves the largest absolute sum |

### Example: nums = [2,-5,1,-4,3,-2]

| Step | Result | Why |
|---|---|---|
| Best positive subarray: [3] alone sums to 3. Best negative subarray: [-5,1,-4] sums to -8 | Best positive: 3, best negative magnitude: 8 | The largest magnitude between the two extremes is 8, from the negative side |
| Answer | 8 | The magnitude of the most negative subarray sum here exceeds any positive subarray's sum |

### Edge case: nums has only one element

When nums has exactly one element, the only non-empty subarrays are that single element, so the answer is simply the absolute value of that element (or 0, if considering the empty subarray and the element is somehow not beneficial, though a single element's absolute value is always >= 0).

---

## 5. How Should We Think?

Before checking every subarray's sum and its absolute value directly, notice the answer must come from one of exactly two extremes: the most positive possible sum, or the most negative possible sum.

> 💡 **Building the Intuition**
> 
> Observation 1: The absolute value of any subarray sum is maximized either by making the sum as POSITIVE as possible, or as NEGATIVE as possible, whichever magnitude turns out larger.  
>   
> Observation 2: Finding the most positive possible subarray sum is exactly the standard Maximum Subarray problem, solvable with Kadane's Algorithm.  
>   
> Observation 3: Finding the most negative possible subarray sum is the exact mirror: run a Kadane's-style recurrence that tracks a running MINIMUM (extend or restart, keeping whichever is smaller) instead of a maximum.  
>   
> Observation 4: Track both running values (best-ending-here for max, and best-ending-here for min) simultaneously in a single pass, and combine the overall best positive sum and the absolute value of the overall best negative sum at the end.  
>   
> Recognizing that a "maximum absolute value" problem often decomposes into "maximum" and "minimum" sub-problems, both solvable by the same underlying technique, is a broadly reusable insight.

This is Kadane's Algorithm run twice in parallel: once in its standard form (tracking a maximum), and once mirrored (tracking a minimum), combined at the end by comparing magnitudes.

---

## 6. Brute Force Solution

For every possible starting index, extend forward one element at a time, tracking the running sum and its absolute value directly.

### Step by step algorithm

- For every possible starting index, walk forward, accumulating a running sum.
- Compare the absolute value of every intermediate running sum against the best found so far.

**python**

```python
def max_absolute_sum(nums):
    n = len(nums)
    best = 0
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]                                             # extend the subarray by one and recompute its sum directly
            best = max(best, abs(total))
    return best


if __name__ == "__main__":
    print(max_absolute_sum([1, -3, 2, 3, -4]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxAbsoluteSum(int[] nums) {
        int n = nums.length;
        int best = 0;
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int end = start; end < n; end++) {
                total += nums[end];                                              // extend the subarray by one and recompute its sum directly
                best = Math.max(best, Math.abs(total));
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxAbsoluteSum(new int[]{1, -3, 2, 3, -4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxAbsoluteSum(vector<int>& nums) {
    int n = (int)nums.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int end = start; end < n; end++) {
            total += nums[end];                                                // extend the subarray by one and recompute its sum directly
            best = max(best, abs(total));
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, -3, 2, 3, -4};
    cout << maxAbsoluteSum(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh running sum is used for every starting position, since each independent walk accumulates its own subarray sum.
- abs(total) is compared against best at every intermediate step, since the maximum-magnitude subarray for a given start could occur partway through, either on the positive or negative side.
- best is initialized to 0, correctly allowing the empty subarray as a valid (zero-magnitude) baseline.

---

## 7. Analyze the Brute Force

Every possible subarray sum's absolute value is checked directly, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions walks forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** restarting the running sum from scratch at every new starting position ignores that both the best positive and best negative subarray sums ending at any position only depend on the position just before it, exactly like standard Kadane's Algorithm.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts its running sum from scratch at every starting position. Instead, run two Kadane's-style recurrences simultaneously: maxEnding tracks the best (most positive) subarray sum ending at the current position, and minEnding tracks the best (most negative) subarray sum ending there, using the mirrored recurrence min(x, minEnding + x). At every step, compare the overall best answer against both maxEnding and the negation of minEnding.

Maintain maxEnding and minEnding, both initialized to 0 (allowing the empty subarray). At each element x, update maxEnding = max(x, maxEnding + x) and minEnding = min(x, minEnding + x). Update best to the maximum of its current value, maxEnding, and -minEnding.

---

## 9. Optimized Solution

Run two Kadane's-style running values in parallel: one tracking the most positive sum ending here, one tracking the most negative.

### Dry run for nums = [1,-3,2,3,-4]

| x | maxEnding = max(x, maxEnding+x) | minEnding = min(x, minEnding+x) | best = max(best, maxEnding, -minEnding) |
|---|---|---|---|
| 1 | max(1, 0+1=1) = 1 | min(1, 0+1=1) = 1 | max(0, 1, -1) = 1 |
| -3 | max(-3, 1-3=-2) = -2 | min(-3, 1-3=-2) = -3 | max(1, -2, 3) = 3 |
| 2 | max(2, -2+2=0) = 2 | min(2, -3+2=-1) = -1 | max(3, 2, 1) = 3 |
| 3 | max(3, 2+3=5) = 5 | min(3, -1+3=2) = 2 | max(3, 5, -2) = 5 |
| -4 | max(-4, 5-4=1) = 1 | min(-4, 2-4=-2) = -4 | max(5, 1, 4) = 5 |

**python**

```python
def max_absolute_sum(nums):
    max_ending = 0                                                          # best (most positive) subarray sum ending here
    min_ending = 0                                                          # best (most negative) subarray sum ending here
    best = 0
    for x in nums:
        max_ending = max(x, max_ending + x)                                 # standard Kadane's, tracking the most positive running sum
        min_ending = min(x, min_ending + x)                                 # mirrored Kadane's, tracking the most negative running sum
        best = max(best, max_ending, -min_ending)
    return best


if __name__ == "__main__":
    print(max_absolute_sum([1, -3, 2, 3, -4]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxAbsoluteSum(int[] nums) {
        int maxEnding = 0;                                                        // best (most positive) subarray sum ending here
        int minEnding = 0;                                                        // best (most negative) subarray sum ending here
        int best = 0;
        for (int x : nums) {
            maxEnding = Math.max(x, maxEnding + x);                                 // standard Kadane's, tracking the most positive running sum
            minEnding = Math.min(x, minEnding + x);                                 // mirrored Kadane's, tracking the most negative running sum
            best = Math.max(best, Math.max(maxEnding, -minEnding));
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxAbsoluteSum(new int[]{1, -3, 2, 3, -4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxAbsoluteSum(vector<int>& nums) {
    int maxEnding = 0;                                                          // best (most positive) subarray sum ending here
    int minEnding = 0;                                                          // best (most negative) subarray sum ending here
    int best = 0;
    for (int x : nums) {
        maxEnding = max(x, maxEnding + x);                                       // standard Kadane's, tracking the most positive running sum
        minEnding = min(x, minEnding + x);                                       // mirrored Kadane's, tracking the most negative running sum
        best = max({best, maxEnding, -minEnding});
    }
    return best;
}

int main() {
    vector<int> nums = {1, -3, 2, 3, -4};
    cout << maxAbsoluteSum(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass tracking both running values, with O(1) work per element.  
> **Space:** O(1) extra.

### Why This Works

The absolute value of a subarray's sum is maximized by whichever extreme, most positive or most negative, has the larger magnitude. Since both extremes independently satisfy the same "best value ending here depends only on the immediately preceding position" property that makes standard Kadane's Algorithm work, tracking both simultaneously and combining them at the end covers every possibility in one linear pass.

| Case | What happens |
|---|---|
| maxEnding + x >= x (extending helps the positive running sum) | Extend the positive running sum |
| minEnding + x <= x (extending helps the negative running sum) | Extend the negative running sum |
| Otherwise (either direction) | Restart that particular running value fresh at x |

### Code walkthrough

- maxEnding and minEnding are both initialized to 0, allowing the empty subarray (sum 0) as a valid baseline for both directions.
- The two recurrences are mirror images of each other: max(x, maxEnding + x) versus min(x, minEnding + x).
- best is updated by comparing against both maxEnding directly and the negation of minEnding, since minEnding itself is a negative number whose magnitude is what actually matters.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (sum from every start, check absolute value) | O(n squared) | O(1) extra | Each starting position independently re-walks, discarding shared work |
| Optimized (dual Kadane's, max and min in parallel) | O(n) | O(1) extra | Two running "best ending here" values (one max, one min) are carried forward together |

---

## 11. Key Takeaways

Recognizing that "maximum absolute value" decomposes into "maximum" and "minimum" sub-problems, both solvable by the same Kadane's recurrence mirrored in direction, is a broadly reusable insight whenever a problem asks for an extreme magnitude rather than a signed extreme.

### Common mistakes

- Running only the standard (maximum) Kadane's pass and forgetting that the most negative subarray sum could have a larger magnitude.
- Comparing maxEnding and minEnding directly instead of negating minEnding before comparing, which would incorrectly always favor the positive side.
- Initializing maxEnding/minEnding to nums[0] instead of 0, which would incorrectly disallow the empty subarray as a valid (zero) baseline, since this problem explicitly allows it.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums has only 1 element | The answer is the absolute value of that element |
| nums is entirely positive | The answer equals the standard Kadane's maximum subarray sum (the entire array, typically) |
| nums is entirely negative | The answer equals the magnitude of the standard Kadane's MINIMUM subarray sum (the entire array, typically) |

### Interview tips

- Explicitly connect this problem to standard Maximum Subarray before coding, framing it as "run Kadane's twice, once mirrored", since recognizing the decomposition is the entire crux of this problem.

> **If The Interviewer Says This, Think This**
> 
> "Maximum ABSOLUTE VALUE of a subarray sum" points toward running Kadane's Algorithm twice: once for the maximum sum, once (mirrored) for the minimum sum, then comparing magnitudes.

### Interview Follow-up Questions

- How would you also report which subarray (max-side or min-side) achieved the answer, and its indices? Track tentative start indices for both running values, resetting them on a restart, and record whichever side's magnitude wins at the end.
- Does this technique generalize to other "extreme magnitude" problems? Yes, whenever a problem asks for an extreme absolute value derived from a quantity that itself has a standard maximizing (or minimizing) algorithm, running both directions and combining is a reusable strategy.
- What if the empty subarray were NOT allowed? The initial values of maxEnding and minEnding would need to start at nums[0] instead of 0, exactly as in the standard (non-absolute) Maximum Subarray problem.

### Pattern Connections

- A direct extension of Maximum Subarray, running the same Kadane's recurrence twice (once mirrored for a minimum), a pattern also seen conceptually in problems requiring both a "best case" and "worst case" swept in a single pass.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (dual Kadane's): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Dual Kadane's Algorithm: a running maximum-ending-here and a running minimum-ending-here, tracked simultaneously
- **Core Idea:** The maximum absolute subarray sum is whichever has the larger magnitude: the best positive sum, or the best negative sum
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** "Maximum absolute value" decomposes into a maximum sub-problem and a mirrored minimum sub-problem, both solvable by the same underlying recurrence
- **Interview Difficulty:** Medium
- **One-line memory trick:** Run Kadane's twice (max and min), answer is the larger magnitude of the two

---

# Practice in the code editor

## Problem

You are given an integer array nums. The absolute sum of a subarray [nums[l], nums[l+1], ..., nums[r-1], nums[r]] is abs(nums[l] + nums[l+1] + ... + nums[r-1] + nums[r]).

Return the maximum absolute sum of any (possibly empty) subarray of nums.

Note that abs(x) is defined as follows:
- If x is a negative integer, then abs(x) = -x.
- If x is a non-negative integer, then abs(x) = x.

A subarray is a contiguous part of the array. The empty subarray has sum 0, so the answer is never negative. A subarray with a very negative sum counts just as much as one with a very positive sum.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the maximum absolute sum.

## Examples

**Example 1**

```
Input:  nums = [1,-3,2,3,-4]
Output: 5
```

The subarray [2,3] has absolute sum = abs(2+3) = abs(5) = 5.
**Example 2**

```
Input:  nums = [2,-5,1,-4,3,-2]
Output: 8
```

The subarray [-5,1,-4] has absolute sum = abs(-5+1-4) = abs(-8) = 8.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The maximum absolute sum is either the most positive possible subarray sum, or the magnitude of the most negative possible subarray sum, whichever is larger.

</details>

<details><summary>Hint 2</summary>

The most positive sum is the standard Maximum Subarray problem, solved with Kadane's Algorithm.

</details>

<details><summary>Hint 3</summary>

Run a second, mirrored Kadane's pass tracking a running minimum instead of maximum, then compare the magnitudes of both results.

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
    // Print the maximum absolute value of the sum of any contiguous
    // subarray of nums (the empty subarray, sum 0, is allowed).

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
        // Print the maximum absolute value of the sum of any contiguous
        // subarray of nums (the empty subarray, sum 0, is allowed).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum absolute value of the sum of any contiguous
    # subarray of nums (the empty subarray, sum 0, is allowed).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum absolute value of the sum of any contiguous
// subarray of nums (the empty subarray, sum 0, is allowed).

```

## Sample test cases

**Test 1**

Input:

```
5
1 -3 2 3 -4
```

Expected output:

```
5
```
**Test 2**

Input:

```
6
2 -5 1 -4 3 -2
```

Expected output:

```
8
```

