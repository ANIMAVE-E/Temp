# Maximum Subarray

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: summing from every starting index versus Kadane's single running "best ending here" recurrence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-subarray

## 1. Problem Statement

Given an integer array **nums**, find the contiguous, non-empty subarray with the largest sum, and return that sum.

![](../images/maximum-subarray/1785010010837-343658893.png)

*At each position, decide to extend the running subarray or restart fresh, whichever gives a bigger sum*

| Aspect | Detail |
|---|---|
| Input | An integer array nums (may contain negative numbers) |
| Output | The largest possible sum of any contiguous, non-empty subarray of nums |
| Goal | Find this in a single linear pass, without checking every possible subarray individually |
| Constraints | 1 <= nums.length <= 10^5; -10^4 <= nums[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the MAXIMUM sum of any contiguous subarray | Kadane's Algorithm: track the best subarray sum ending at each position |
| A running sum could go negative partway through | A negative running sum only ever drags down whatever comes after it, so it's never worth keeping |
| At each position, only two choices matter: extend or restart | A simple O(1) decision per element: max(current element alone, previous running sum + current element) |

---

## 3. Understand the Problem

Given an integer array nums, possibly containing negative numbers, find the largest possible sum achievable by any contiguous, non-empty subarray.

> **Analogy: A Hiker Tracking Net Elevation Gain**
> 
> Like a hiker tracking net elevation change along a trail with both uphill and downhill stretches, wanting to know the best possible net gain over any single continuous stretch of the hike. If the net change so far has gone negative, it's never worth carrying that deficit forward. It's always better to start measuring fresh from the current point, since a negative starting balance can only make every future stretch look worse than it truly is.

![](../images/maximum-subarray/1785010012833-351952630.png)

*A negative running sum is discarded by restarting fresh, since it can only hurt what follows*

---

## 4. Understand with Examples

### Example: nums = [-2,1,-3,4,-1,2,1,-5,4]

| Step | Result | Why |
|---|---|---|
| The subarray [4,-1,2,1] (indices 3-6) sums to 6 | Maximum sum: 6 | This is the largest sum achievable by any contiguous subarray here |
| Answer | 6 | No other contiguous subarray achieves a higher sum |

### Example: nums = [5,4,-1,7,8]

| Step | Result | Why |
|---|---|---|
| The entire array [5,4,-1,7,8] sums to 23 | Maximum sum: 23 | Even though -1 appears in the middle, the surrounding positive values make keeping the entire array optimal |
| Answer | 23 | The whole array is the best possible subarray here |

### Edge case: nums has only one element

When nums has exactly one element, that single element is the only possible non-empty subarray, so it is trivially the answer, regardless of its sign.

---

## 5. How Should We Think?

Before checking every possible subarray's sum directly, notice that at any given position, only one running decision ever matters: keep extending, or start over.

> 💡 **Building the Intuition**
> 
> Observation 1: For any ending position, the best subarray ending exactly there either extends the best subarray ending at the previous position, or starts fresh at the current position alone.  
>   
> Observation 2: If the best running sum ending at the previous position is negative, carrying it forward can only make the current position's sum worse than the current element by itself.  
>   
> Observation 3: So the recurrence is simply: current = max(nums[i], current + nums[i]), always keeping the better of "extend" versus "restart here".  
>   
> Observation 4: Track the overall best sum seen across every position's "current" value throughout a single linear pass.  
>   
> Recognizing that only the immediately preceding running sum matters (not the entire history) is what collapses an apparently expensive all-subarrays search into a single O(1)-per-element decision.

This is the classic Kadane's Algorithm pattern: maintain a running "best sum ending here" value, discarding it and restarting whenever it would only hurt what comes next.

---

## 6. Brute Force Solution

For every possible starting index, extend forward one element at a time, tracking the running sum directly.

### Step by step algorithm

- For every possible starting index, walk forward, accumulating a running sum.
- Compare every intermediate running sum against the best found so far.

**python**

```python
def max_sub_array(nums):
    n = len(nums)
    best = nums[0]
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]                                             # extend the subarray by one and recompute its sum directly
            best = max(best, total)
    return best


if __name__ == "__main__":
    print(max_sub_array([-2, 1, -3, 4, -1, 2, 1, -5, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSubArray(int[] nums) {
        int n = nums.length;
        int best = nums[0];
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int end = start; end < n; end++) {
                total += nums[end];                                              // extend the subarray by one and recompute its sum directly
                best = Math.max(best, total);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSubArray(new int[]{-2, 1, -3, 4, -1, 2, 1, -5, 4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubArray(vector<int>& nums) {
    int n = (int)nums.size();
    int best = nums[0];
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int end = start; end < n; end++) {
            total += nums[end];                                                // extend the subarray by one and recompute its sum directly
            best = max(best, total);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
    cout << maxSubArray(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh running sum is used for every starting position, since each independent walk accumulates its own subarray sum.
- best is compared against every intermediate sum, not just the final one, since the maximum for a given start could occur partway through.
- best is initialized to nums[0] rather than 0, ensuring an all-negative array still returns a correct (negative) answer.

---

## 7. Analyze the Brute Force

Every possible subarray sum is checked directly via its running sum, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions walks forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** restarting the running sum from scratch at every new starting position ignores that the best subarray ending at any position only ever depends on the best subarray ending at the immediately preceding position, which can be tracked incrementally instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts its running sum from scratch at every starting position. Instead, maintain a single running value: the best subarray sum ending exactly at the current position. At each step, this value either extends the previous one (adding the current element) or discards it and restarts fresh at the current element alone, whichever is larger. Track the overall best value seen across the whole pass.

Maintain current, the best subarray sum ending at the current position, and best, the best subarray sum seen anywhere so far. At each step, update current to max(nums[i], current + nums[i]), then update best to max(best, current).

---

## 9. Optimized Solution

Track a single running "best ending here" value, restarting it whenever continuing would only hurt.

### Dry run for nums = [-2,1,-3,4,-1,2,1,-5,4]

| i | nums[i] | current = max(nums[i], current + nums[i]) | best |
|---|---|---|---|
| 0 | -2 | -2 (initial) | -2 |
| 1 | 1 | max(1, -2+1=-1) = 1 | 1 |
| 2 | -3 | max(-3, 1-3=-2) = -2 | 1 |
| 3 | 4 | max(4, -2+4=2) = 4 | 4 |
| 4 | -1 | max(-1, 4-1=3) = 3 | 4 |
| 5 | 2 | max(2, 3+2=5) = 5 | 5 |
| 6 | 1 | max(1, 5+1=6) = 6 | 6 |
| 7 | -5 | max(-5, 6-5=1) = 1 | 6 |
| 8 | 4 | max(4, 1+4=5) = 5 | 6 |

**python**

```python
def max_sub_array(nums):
    best = nums[0]
    current = nums[0]                                                      # best subarray sum ending exactly at the current position
    for i in range(1, len(nums)):
        current = max(nums[i], current + nums[i])                          # either extend the previous subarray, or restart fresh here
        best = max(best, current)
    return best


if __name__ == "__main__":
    print(max_sub_array([-2, 1, -3, 4, -1, 2, 1, -5, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSubArray(int[] nums) {
        int best = nums[0];
        int current = nums[0];                                                   // best subarray sum ending exactly at the current position
        for (int i = 1; i < nums.length; i++) {
            current = Math.max(nums[i], current + nums[i]);                        // either extend the previous subarray, or restart fresh here
            best = Math.max(best, current);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSubArray(new int[]{-2, 1, -3, 4, -1, 2, 1, -5, 4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubArray(vector<int>& nums) {
    int best = nums[0];
    int current = nums[0];                                                     // best subarray sum ending exactly at the current position
    for (int i = 1; i < (int)nums.size(); i++) {
        current = max(nums[i], current + nums[i]);                               // either extend the previous subarray, or restart fresh here
        best = max(best, current);
    }
    return best;
}

int main() {
    vector<int> nums = {-2, 1, -3, 4, -1, 2, 1, -5, 4};
    cout << maxSubArray(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with O(1) work per element.  
> **Space:** O(1) extra.

### Why This Works

current always represents the best possible subarray sum that ends exactly at the current position. Since any subarray ending here either includes the element just before it or doesn't, the only two candidates worth comparing are "extend the previous best" and "start fresh here", and taking the larger of the two is always correct. best simply tracks the overall maximum across every position's current value, since the true answer could end anywhere.

| Case | What happens |
|---|---|
| current + nums[i] >= nums[i] (previous running sum was non-negative) | Extend: keep accumulating onto the previous subarray |
| current + nums[i] < nums[i] (previous running sum was negative) | Restart: discard the negative running sum and begin fresh at nums[i] |

### Code walkthrough

- current and best are both initialized to nums[0], correctly handling arrays that are entirely negative.
- The single max(nums[i], current + nums[i]) expression captures the entire "extend or restart" decision in one line.
- best is updated every iteration, since the globally best subarray could end at any position, not just the last one.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (sum from every start) | O(n squared) | O(1) extra | Each starting position independently re-walks, discarding shared work |
| Optimized (Kadane's Algorithm) | O(n) | O(1) extra | A single running "best ending here" value is carried forward across the whole pass |

---

## 11. Key Takeaways

Kadane's Algorithm rests on the observation that the best subarray ending at any position depends only on the best subarray ending at the position just before it, never on anything further back, collapsing an apparently O(n squared) search into a single linear pass.

### Common mistakes

- Initializing best (or current) to 0 instead of nums[0], which breaks on all-negative arrays by incorrectly allowing an "empty subarray" of sum 0 to win.
- Comparing current + nums[i] against 0 instead of against nums[i] alone to decide whether to restart, which is a subtly different (and less standard) formulation that still needs the same careful all-negative handling.
- Forgetting to update best on every iteration, and only checking it at the very end, which misses cases where the true maximum subarray ends earlier than the last position.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums has only 1 element | That single element is the answer, regardless of its sign |
| nums is entirely negative | The answer is the largest (least negative) single element, since every subarray of length > 1 would only be more negative |
| nums is entirely positive | The answer is the sum of the entire array |

### Interview tips

- State the core recurrence (extend vs. restart) explicitly and explain WHY a negative running sum is always safe to discard, since this justification is exactly what separates a memorized answer from genuine understanding.

> **If The Interviewer Says This, Think This**
> 
> "Maximum sum of a contiguous subarray" is the canonical signal for Kadane's Algorithm: track a running "best ending here" value, discarding it whenever it goes negative.

### Interview Follow-up Questions

- How would you also report the actual subarray, not just its sum? Track a tentative start index, resetting it whenever a restart happens, and record the (start, end) pair whenever best is updated.
- How would this change if the array were circular (the end wraps to the start)? This becomes Maximum Sum Circular Subarray, requiring an additional case analysis comparing the standard Kadane's result against total-sum-minus-minimum-subarray-sum.
- What if you needed the maximum sum using at most k elements? This becomes a different sliding-window or prefix-sum-based problem, since Kadane's recurrence alone doesn't track subarray length.

### Pattern Connections

- The foundational technique for this entire category; nearly every other Kadane's Algorithm problem (Maximum Absolute Sum, Longest Turbulent Subarray, Maximum Sum Circular Subarray) is a variation of this same "track the best value ending here, decide whether to extend or restart" recurrence.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (Kadane's Algorithm): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Kadane's Algorithm: a single running "best subarray sum ending here" value
- **Core Idea:** At each position, either extend the previous running sum or restart fresh, whichever is larger; a negative running sum is never worth carrying forward
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The best subarray ending at any position depends only on the best subarray ending at the position just before it
- **Interview Difficulty:** Easy
- **One-line memory trick:** current = max(nums[i], current + nums[i]); best = max(best, current)

---

# Practice in the code editor

## Problem

Given an integer array nums, find the subarray with the largest sum, and return its sum.

A subarray is a contiguous non-empty sequence of elements within an array. Because the subarray must be non-empty, the answer is the largest single element when every element is negative. When all elements are positive, the whole array is the best subarray.

Follow-up: If you have figured out the O(n) solution, try coding another solution using the divide and conquer approach, which is more subtle.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the largest subarray sum.

## Examples

**Example 1**

```
Input:  nums = [-2,1,-3,4,-1,2,1,-5,4]
Output: 6
```

The subarray [4,-1,2,1] has the largest sum 6.
**Example 2**

```
Input:  nums = [1]
Output: 1
```

The subarray [1] has the largest sum 1.
**Example 3**

```
Input:  nums = [5,4,-1,7,8]
Output: 23
```

The subarray [5,4,-1,7,8] has the largest sum 23.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The best subarray ending at any position either extends the best subarray ending at the position before it, or starts fresh at the current element alone.

</details>

<details><summary>Hint 2</summary>

A negative running sum is never worth carrying forward, since it can only make what follows worse.

</details>

<details><summary>Hint 3</summary>

Track a running 'best sum ending here' value, updating it to max(nums[i], current + nums[i]) at each step, and record the overall maximum seen.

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
    // Print the largest sum of any contiguous, non-empty subarray of nums.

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
        // Print the largest sum of any contiguous, non-empty subarray of nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the largest sum of any contiguous, non-empty subarray of nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the largest sum of any contiguous, non-empty subarray of nums.

```

## Sample test cases

**Test 1**

Input:

```
9
-2 1 -3 4 -1 2 1 -5 4
```

Expected output:

```
6
```
**Test 2**

Input:

```
1
1
```

Expected output:

```
1
```
**Test 3**

Input:

```
5
5 4 -1 7 8
```

Expected output:

```
23
```

