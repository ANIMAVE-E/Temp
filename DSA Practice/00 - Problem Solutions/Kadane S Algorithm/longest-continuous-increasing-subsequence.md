# Longest Continuous Increasing Subsequence

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: walking forward from every start versus a single Kadane's-style running streak counter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-continuous-increasing-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-continuous-increasing-subsequence

## 1. Problem Statement

Given an unsorted array of integers **nums**, return the length of the longest CONTINUOUS (contiguous) increasing subsequence: a run of consecutive elements where each is strictly greater than the one before it.

![](../images/longest-continuous-increasing-subsequence/1785010312470-41392568.png)

*Extend a running streak while strictly increasing; reset to 1 the moment it breaks*

| Aspect | Detail |
|---|---|
| Input | An integer array nums |
| Output | The length of the longest run of consecutive elements that is strictly increasing |
| Goal | Find this in a single linear pass, without checking every possible starting position separately |
| Constraints | 1 <= nums.length <= 10^4; -10^9 <= nums[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the longest run of CONSECUTIVE elements meeting a condition | Track a running streak length, resetting it whenever the condition breaks, exactly like Kadane's "extend or restart" recurrence |
| The condition ("strictly increasing") only ever depends on the immediately preceding element | A single O(1) decision per element: extend the streak, or reset it to 1 |
| CONTINUOUS (contiguous), not a general (non-contiguous) increasing subsequence | This is much simpler than the classic Longest Increasing Subsequence, needing no DP or binary search at all |

---

## 3. Understand the Problem

Given an array nums, find the length of the longest stretch of consecutive elements where each one is strictly larger than the element right before it.

> **Analogy: Counting the Longest Unbroken Climb**
> 
> Like hiking along a trail and tracking the longest unbroken uphill climb, where "unbroken" means every single step must go strictly higher than the step before it. The moment a step goes flat or downhill, the current climb streak ends completely, and a brand new streak of length 1 begins from that point.

![](../images/longest-continuous-increasing-subsequence/1785010314346-33311830.png)

*Every element either continues the current climb or breaks it, resetting the streak*

---

## 4. Understand with Examples

### Example: nums = [1,3,5,4,7]

| Step | Result | Why |
|---|---|---|
| The run [1,3,5] (indices 0-2) is strictly increasing | Streak length 3 | Each element (3, then 5) is strictly greater than the one before it |
| At index 3, nums[3]=4 is not greater than nums[2]=5, so the streak resets to length 1; it then grows to length 2 with [4,7] | Final streaks: 3, then 2 | The streak breaks at index 3, and a new streak begins there |
| Answer | 3 | The longest streak found anywhere is length 3, from [1,3,5] |

### Example: nums = [2,2,2,2,2]

| Step | Result | Why |
|---|---|---|
| Every element equals the one before it, never strictly greater | Every streak has length 1 | Since the increase must be STRICT, equal consecutive elements never extend a streak |
| Answer | 1 | No streak of length 2 or more exists, since no element is strictly greater than its predecessor |

---

## 5. How Should We Think?

Before checking every possible starting position and walking forward from each one, notice that the streak length at any position only ever depends on the position right before it.

> 💡 **Building the Intuition**
> 
> Observation 1: The length of the increasing streak ending at position i is either (the streak ending at i-1) + 1, if nums[i] > nums[i-1], or exactly 1, if it isn't.  
>   
> Observation 2: This mirrors Kadane's Algorithm's "extend or restart" recurrence exactly, just applied to a streak LENGTH instead of a running SUM.  
>   
> Observation 3: A single running variable, current, can track this streak length, updated in O(1) at each position based only on comparing the current and previous elements.  
>   
> Observation 4: Track the maximum value of current seen across the whole pass.  
>   
> Recognizing this as "Kadane's Algorithm, but for streak length instead of sum" immediately suggests the same single-pass, O(1)-per-element technique.

This is a direct structural cousin of Kadane's Algorithm: instead of tracking a running sum that resets when it goes negative, track a running streak length that resets to 1 whenever the increasing condition breaks.

---

## 6. Brute Force Solution

For every possible starting index, extend forward as long as the sequence keeps strictly increasing.

### Step by step algorithm

- For every possible starting index, walk forward while each next element is strictly greater than the previous one.
- Track the length of the longest such walk found across every starting position.

**python**

```python
def find_length_of_lcis(nums):
    n = len(nums)
    best = 1
    for start in range(n):
        length = 1
        end = start
        while end + 1 < n and nums[end + 1] > nums[end]:                     # keep extending while strictly increasing
            end += 1
            length += 1
        best = max(best, length)
    return best


if __name__ == "__main__":
    print(find_length_of_lcis([1, 3, 5, 4, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int findLengthOfLCIS(int[] nums) {
        int n = nums.length;
        int best = 1;
        for (int start = 0; start < n; start++) {
            int length = 1;
            int end = start;
            while (end + 1 < n && nums[end + 1] > nums[end]) {                     // keep extending while strictly increasing
                end++;
                length++;
            }
            best = Math.max(best, length);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findLengthOfLCIS(new int[]{1, 3, 5, 4, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLengthOfLCIS(vector<int>& nums) {
    int n = (int)nums.size();
    int best = 1;
    for (int start = 0; start < n; start++) {
        int length = 1;
        int end = start;
        while (end + 1 < n && nums[end + 1] > nums[end]) {                       // keep extending while strictly increasing
            end++;
            length++;
        }
        best = max(best, length);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 3, 5, 4, 7};
    cout << findLengthOfLCIS(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Every starting index is tried explicitly, since this brute force does not yet share work between overlapping streaks.
- The inner walk stops the moment the strictly-increasing condition fails, since continuing further from this same start could never help.
- best only ever increases, tracking the single longest streak found across every starting position.

---

## 7. Analyze the Brute Force

Every possible starting position is checked directly, walking forward while strictly increasing, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can walk forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** restarting the walk from scratch at every new starting position ignores that the streak length at any position depends only on the position immediately before it, exactly like Kadane's Algorithm.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force re-walks from every starting position independently. Instead, maintain a single running streak length: at each position, either extend it by 1 (if the current element is strictly greater than the previous one) or reset it to 1 (otherwise). Track the maximum streak length seen throughout this single linear pass.

Maintain current, the length of the increasing streak ending at the current position, and best, the longest streak seen anywhere so far. At each position (from the second element onward), update current based on whether nums[i] > nums[i-1], then update best.

---

## 9. Optimized Solution

Track a single running streak length, resetting it to 1 whenever the strictly-increasing condition breaks.

### Dry run for nums = [1,3,5,4,7]

| i | nums[i] | nums[i-1] | Comparison | current | best |
|---|---|---|---|---|---|
| 0 | 1 | - | (initial) | 1 | 1 |
| 1 | 3 | 1 | 3 > 1, extend | 2 | 2 |
| 2 | 5 | 3 | 5 > 3, extend | 3 | 3 |
| 3 | 4 | 5 | 4 is not > 5, reset | 1 | 3 |
| 4 | 7 | 4 | 7 > 4, extend | 2 | 3 |

**python**

```python
def find_length_of_lcis(nums):
    best = 1
    current = 1                                                             # length of the increasing streak ending at the current position
    for i in range(1, len(nums)):
        if nums[i] > nums[i - 1]:
            current += 1                                                    # still climbing, extend the streak
        else:
            current = 1                                                     # streak broken, reset to a fresh streak of length 1
        best = max(best, current)
    return best


if __name__ == "__main__":
    print(find_length_of_lcis([1, 3, 5, 4, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int findLengthOfLCIS(int[] nums) {
        int best = 1;
        int current = 1;                                                          // length of the increasing streak ending at the current position
        for (int i = 1; i < nums.length; i++) {
            if (nums[i] > nums[i - 1]) {
                current++;                                                         // still climbing, extend the streak
            } else {
                current = 1;                                                        // streak broken, reset to a fresh streak of length 1
            }
            best = Math.max(best, current);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findLengthOfLCIS(new int[]{1, 3, 5, 4, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLengthOfLCIS(vector<int>& nums) {
    int best = 1;
    int current = 1;                                                            // length of the increasing streak ending at the current position
    for (int i = 1; i < (int)nums.size(); i++) {
        if (nums[i] > nums[i - 1]) {
            current++;                                                           // still climbing, extend the streak
        } else {
            current = 1;                                                          // streak broken, reset to a fresh streak of length 1
        }
        best = max(best, current);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 3, 5, 4, 7};
    cout << findLengthOfLCIS(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with O(1) work per element.  
> **Space:** O(1) extra.

### Why This Works

current always represents the length of the increasing streak ending exactly at the current position. Since a streak either continues from the position right before it (if strictly increasing) or must restart entirely (if not), the recurrence needs no information from any position further back than the immediately preceding one, exactly mirroring why Kadane's Algorithm's running sum only depends on the previous position.

| Case | What happens |
|---|---|
| nums[i] > nums[i-1] | Extend the current streak by 1 |
| nums[i] <= nums[i-1] | Reset the current streak to length 1, starting fresh at position i |

### Code walkthrough

- current and best are both initialized to 1, since a single element is trivially an increasing streak of length 1.
- The comparison nums[i] > nums[i-1] uses strict inequality, correctly treating equal consecutive elements as breaking the streak.
- best is updated every iteration, since the longest streak could end at any position, not just the last one.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk from every start) | O(n squared) | O(1) extra | Each starting position independently re-walks, discarding shared work |
| Optimized (Kadane's-style running streak) | O(n) | O(1) extra | A single running "streak ending here" value is carried forward across the whole pass |

---

## 11. Key Takeaways

This problem is structurally identical to Kadane's Algorithm, just tracking a streak LENGTH that resets to 1 on a broken condition, instead of a running SUM that resets to the current element on a negative running total.

### Common mistakes

- Using a non-strict comparison (>=) instead of strict (>), which would incorrectly extend the streak across equal consecutive elements.
- Resetting current to 0 instead of 1 when the streak breaks, which would undercount the length of the fresh streak starting at the current position.
- Confusing this with the general (non-contiguous) Longest Increasing Subsequence problem, which requires a substantially more complex DP or binary-search-based solution; this "continuous" version needs neither.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums has only 1 element | The answer is always 1 |
| nums is entirely non-decreasing but with repeated values (e.g., all equal) | The answer is 1, since strict increase is required at every step |
| nums is entirely strictly increasing | The answer is nums.length, the entire array |

### Interview tips

- Explicitly name the connection to Kadane's Algorithm ("same extend-or-reset recurrence, just for streak length instead of sum"), since recognizing this structural similarity demonstrates strong pattern transfer rather than treating this as an unrelated new problem.

> **If The Interviewer Says This, Think This**
> 
> "Longest run of CONSECUTIVE elements satisfying a simple pairwise condition" points toward a single running streak counter, reset whenever the condition breaks, mirroring Kadane's Algorithm's structure exactly.

### Interview Follow-up Questions

- How would you also report the actual streak (start and end indices)? Track a tentative start index, resetting it whenever the streak breaks, and record the (start, end) pair whenever best is updated.
- How does this differ from the general Longest Increasing Subsequence problem? That problem allows the subsequence to skip elements (non-contiguous), requiring O(n log n) DP with binary search; this "continuous" version only ever looks at strictly consecutive array elements, needing just a single linear pass.
- What if the condition were "non-decreasing" instead of "strictly increasing"? Simply change the comparison from > to >=, and the same running-streak technique still applies unchanged.

### Pattern Connections

- A direct structural cousin of Kadane's Algorithm (Maximum Subarray), applying the same "extend or reset based only on the immediately preceding state" recurrence to a streak length instead of a running sum.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (Kadane's-style running streak): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Kadane's-style running streak counter, resetting to 1 whenever the strictly-increasing condition breaks
- **Core Idea:** The streak ending at any position either extends the streak from the position before it, or restarts fresh, depending only on that one prior comparison
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** This is structurally identical to Kadane's Algorithm, just tracking a streak length instead of a running sum
- **Interview Difficulty:** Easy
- **One-line memory trick:** current = nums[i] > nums[i-1] ? current + 1 : 1; best = max(best, current)

---

# Practice in the code editor

## Problem

Given an unsorted array of integers nums, return the length of the longest continuous increasing subsequence (i.e. subarray). The subsequence must be strictly increasing.

A continuous increasing subsequence is defined by two indices l and r (l < r) such that it is [nums[l], nums[l + 1], ..., nums[r - 1], nums[r]] and for each l <= i < r, nums[i] < nums[i + 1].

A single element on its own counts as a continuous increasing subsequence of length 1, so the answer is always at least 1. Equal neighbours break the run because the increase must be strict.

Input format: The first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the length of the longest continuous increasing subsequence.

## Examples

**Example 1**

```
Input:  nums = [1,3,5,4,7]
Output: 3
```

The longest continuous increasing subsequence is [1,3,5] with length 3. Even though [1,3,5,7] is an increasing subsequence, it is not continuous because 5 and 7 are separated by 4.
**Example 2**

```
Input:  nums = [2,2,2,2,2]
Output: 1
```

The longest continuous increasing subsequence is [2] with length 1. Note that it must be strictly increasing.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The increasing streak ending at any position depends only on whether the current element is strictly greater than the one right before it.

</details>

<details><summary>Hint 2</summary>

This mirrors Kadane's Algorithm's extend-or-reset recurrence, just applied to a streak length instead of a running sum.

</details>

<details><summary>Hint 3</summary>

Track a running streak counter, resetting it to 1 whenever the strictly-increasing condition breaks, and record the maximum seen.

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
    // Print the length of the longest continuous (contiguous) strictly
    // increasing run of elements in nums.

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
        // Print the length of the longest continuous (contiguous) strictly
        // increasing run of elements in nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the longest continuous (contiguous) strictly
    # increasing run of elements in nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the length of the longest continuous (contiguous) strictly
// increasing run of elements in nums.

```

## Sample test cases

**Test 1**

Input:

```
5
1 3 5 4 7
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
2 2 2 2 2
```

Expected output:

```
1
```

