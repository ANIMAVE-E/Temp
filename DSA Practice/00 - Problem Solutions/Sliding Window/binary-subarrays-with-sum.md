# Binary Subarrays with Sum

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: checking every subarray sum directly versus the atMost(goal) - atMost(goal-1) reduction using a variable-size sliding window.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-subarrays-with-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-subarrays-with-sum

## 1. Problem Statement

Given a binary array **nums** and an integer **goal**, return the number of non-empty subarrays whose sum equals exactly goal.

![](../images/binary-subarrays-with-sum/1785009109991-676514985.png)

*Count subarrays with sum <= goal, minus those with sum <= goal - 1, to isolate exactly goal*

| Aspect | Detail |
|---|---|
| Input | A binary array nums (values 0 or 1), and an integer goal |
| Output | The count of contiguous subarrays whose elements sum to exactly goal |
| Goal | Find this count in a single linear pass (or two), without checking every possible subarray individually |
| Constraints | 1 <= nums.length <= 3 * 10^4; nums[i] is 0 or 1; 0 <= goal <= nums.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the COUNT of subarrays matching an EXACT sum | Reframe "exactly goal" as "at most goal" minus "at most (goal - 1)" |
| All elements are non-negative (here, binary) | A variable-size sliding window works for "at most" counting, since the running sum only ever grows as the window grows |
| A fixed target with monotonic sum behavior | The classic atMost(k) - atMost(k-1) counting trick, reusable whenever exact-count problems reduce to a monotonic at-most count |

---

## 3. Understand the Problem

Given a binary array nums and an integer goal, count how many contiguous subarrays sum to exactly goal.

> **Analogy: Counting Baskets With Exactly N Apples, Via Two Easier Counts**
> 
> Like wanting to know how many ways exist to pick a contiguous run of baskets containing exactly N total apples, but it's easier to instead count "runs with at most N apples" and "runs with at most N-1 apples" separately, since counting an upper bound with a sliding window is much simpler than counting an exact target directly. The difference between those two easier counts is exactly the answer.

![](../images/binary-subarrays-with-sum/1785009111778-566393304.png)

*atMost is easy to count directly with a sliding window; subtracting isolates the exact target*

---

## 4. Understand with Examples

### Example: nums = [1,0,1,0,1], goal = 2

| Step | Result | Why |
|---|---|---|
| Count of subarrays with sum <= 2: 14. Count of subarrays with sum <= 1: 10 | atMost(2) = 14, atMost(1) = 10 | Every subarray with sum exactly 2 is counted in atMost(2) but not in atMost(1) |
| Answer | 4 | 14 - 10 = 4: the subarrays [1,0,1], [0,1,0,1], [1,0,1,0], and [1,0,1,0,1] shifted appropriately all sum to exactly 2 |

### Example: nums = [0,0,0,0,0], goal = 0

| Step | Result | Why |
|---|---|---|
| Every possible non-empty subarray sums to 0, since all elements are 0 | atMost(0) = 15 (all C(5,2)+5 = 15 subarrays), atMost(-1) = 0 | Every one of the 15 possible non-empty subarrays of a length-5 array qualifies |
| Answer | 15 | 15 - 0 = 15 |

### Edge case: goal = 0

When goal is 0, atMost(goal - 1) becomes atMost(-1), which is defined as 0 directly (no subarray can have a negative sum), so the answer reduces to simply atMost(0).

---

## 5. How Should We Think?

Before checking every possible subarray's sum directly, notice that counting an exact target is harder than counting an upper bound, and the two are related by a simple subtraction.

> 💡 **Building the Intuition**
> 
> Observation 1: All elements of nums are non-negative, so as a window's right boundary grows, its sum can only stay the same or increase, and shrinking from the left can only decrease it. This monotonic behavior is exactly what makes a variable-size sliding window valid for counting "sum <= limit" subarrays.  
>   
> Observation 2: Counting subarrays with sum EXACTLY equal to goal is significantly harder to do directly with a sliding window, since the window can't just grow or shrink monotonically toward an exact target.  
>   
> Observation 3: However, "exactly goal" is precisely "at most goal" minus "at most (goal - 1)", and "at most" is straightforward to count: for every right endpoint, once the window's sum exceeds the limit, shrink from the left until it doesn't; every subarray ending at that right endpoint, starting anywhere from the current left to right, has sum at most the limit, contributing (right - left + 1) to the count.  
>   
> Observation 4: Compute atMost(goal) and atMost(goal - 1) using this technique, and subtract.  
>   
> Recognizing the atMost(k) - atMost(k-1) reduction is a broadly reusable trick whenever an "exactly k" counting problem can be reduced to a monotonic "at most k" one.

This is the classic "at most k" counting sliding window pattern, applied twice and subtracted, to isolate an exact-count target.

---

## 6. Brute Force Solution

For every possible starting index, extend forward one element at a time, checking whether the running sum equals goal exactly.

### Step by step algorithm

- For every possible starting index, walk forward, accumulating a running sum.
- Whenever the running sum equals goal exactly, increment the count.

**python**

```python
def num_subarrays_with_sum(nums, goal):
    n = len(nums)
    count = 0
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]                                             # extend the subarray by one and recompute its sum directly
            if total == goal:
                count += 1
    return count


if __name__ == "__main__":
    print(num_subarrays_with_sum([1, 0, 1, 0, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int numSubarraysWithSum(int[] nums, int goal) {
        int n = nums.length;
        int count = 0;
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int end = start; end < n; end++) {
                total += nums[end];                                              // extend the subarray by one and recompute its sum directly
                if (total == goal) count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numSubarraysWithSum(new int[]{1, 0, 1, 0, 1}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubarraysWithSum(vector<int>& nums, int goal) {
    int n = (int)nums.size();
    int count = 0;
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int end = start; end < n; end++) {
            total += nums[end];                                                // extend the subarray by one and recompute its sum directly
            if (total == goal) count++;
        }
    }
    return count;
}

int main() {
    vector<int> nums = {1, 0, 1, 0, 1};
    cout << numSubarraysWithSum(nums, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh running sum is used for every starting position, since each independent walk accumulates its own subarray sum.
- The sum is never reset mid-walk, since every extension naturally builds on the previous partial sum.
- count increments every time the running sum happens to equal goal exactly, regardless of whether it exceeded goal before or after.

---

## 7. Analyze the Brute Force

Every possible subarray is checked directly via its running sum, so the correct count is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions walks forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** checking every (start, end) pair directly ignores that "at most" counting with a monotonic sum admits a linear-time sliding window solution, and that the exact-count target can be derived from two such at-most counts.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every subarray's exact sum directly. Instead, define atMost(limit) as the count of subarrays with sum <= limit, computed via a single sliding window pass (since all elements are non-negative, the window's sum only ever grows as it grows and shrinks as it shrinks, making the "shrink until valid" logic always correct). Then, since "exactly goal" is "at most goal" minus "at most (goal - 1)", compute atMost(goal) and atMost(goal - 1) and subtract.

Implement atMost(limit) as a standard variable-size sliding window: grow the window by advancing right, adding to a running sum; whenever the sum exceeds limit, shrink from the left. For every right endpoint, add (right - left + 1) to the running subarray count, since every subarray from left to right (inclusive) up to this right endpoint has sum at most limit. The final answer is atMost(goal) - atMost(goal - 1).

---

## 9. Optimized Solution

Compute atMost(goal) and atMost(goal - 1) using a variable-size sliding window each, then subtract.

### Dry run for nums = [1,0,1,0,1], goal = 2: computing atMost(2)

| right | Value | sum | left | Window size (right-left+1) | Running count |
|---|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 2 | 3 |
| 2 | 1 | 2 | 0 | 3 | 6 |
| 3 | 0 | 2 | 0 | 4 | 10 |
| 4 | 1 | 2 | 1 (shrunk once, removing index 0) | 4 | 14 |

### Dry run for nums = [1,0,1,0,1], goal - 1 = 1: computing atMost(1)

| right | Value | sum | left | Window size (right-left+1) | Running count |
|---|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 2 | 3 |
| 2 | 1 | 1 | 1 (shrunk once, removing index 0) | 2 | 5 |
| 3 | 0 | 1 | 1 | 3 | 8 |
| 4 | 1 | 1 | 3 (shrunk twice, removing indices 1,2) | 2 | 10 |

> **Final answer**
> 
> atMost(2) - atMost(1) = 14 - 10 = 4, matching the expected answer.

**python**

```python
def num_subarrays_with_sum(nums, goal):
    def at_most(limit):
        if limit < 0:
            return 0
        left = 0
        total = 0
        subarrays = 0
        for right in range(len(nums)):
            total += nums[right]
            while total > limit:
                total -= nums[left]                                         # too much sum, shrink from the left
                left += 1
            subarrays += right - left + 1                                    # every subarray ending at 'right' starting from left..right qualifies
        return subarrays

    return at_most(goal) - at_most(goal - 1)                                # exactly goal = (sum <= goal) minus (sum <= goal - 1)


if __name__ == "__main__":
    print(num_subarrays_with_sum([1, 0, 1, 0, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int atMost(int[] nums, int limit) {
        if (limit < 0) return 0;
        int left = 0;
        int total = 0;
        int subarrays = 0;
        for (int right = 0; right < nums.length; right++) {
            total += nums[right];
            while (total > limit) {
                total -= nums[left];                                              // too much sum, shrink from the left
                left++;
            }
            subarrays += right - left + 1;                                          // every subarray ending at 'right' starting from left..right qualifies
        }
        return subarrays;
    }

    int numSubarraysWithSum(int[] nums, int goal) {
        return atMost(nums, goal) - atMost(nums, goal - 1);                          // exactly goal = (sum <= goal) minus (sum <= goal - 1)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numSubarraysWithSum(new int[]{1, 0, 1, 0, 1}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int atMost(vector<int>& nums, int limit) {
    if (limit < 0) return 0;
    int left = 0;
    int total = 0;
    int subarrays = 0;
    for (int right = 0; right < (int)nums.size(); right++) {
        total += nums[right];
        while (total > limit) {
            total -= nums[left];                                                 // too much sum, shrink from the left
            left++;
        }
        subarrays += right - left + 1;                                             // every subarray ending at 'right' starting from left..right qualifies
    }
    return subarrays;
}

int numSubarraysWithSum(vector<int>& nums, int goal) {
    return atMost(nums, goal) - atMost(nums, goal - 1);                              // exactly goal = (sum <= goal) minus (sum <= goal - 1)
}

int main() {
    vector<int> nums = {1, 0, 1, 0, 1};
    cout << numSubarraysWithSum(nums, 2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since each atMost call runs a single linear sliding window pass, and there are only 2 such calls.  
> **Space:** O(1) extra.

### Why This Works

Because every element is non-negative, a window's sum only ever increases as it grows and decreases as it shrinks, guaranteeing that "shrink until sum <= limit" always finds the correct, unique boundary. For each right endpoint, every subarray from some left' (left <= left' <= right) to right has sum at most limit, contributing exactly (right - left + 1) new valid subarrays. Subtracting atMost(goal - 1) from atMost(goal) removes every subarray with sum strictly less than goal, leaving only those with sum exactly goal.

| Case | What happens |
|---|---|
| goal = 0 | atMost(goal - 1) = atMost(-1) is defined as 0 directly, since no subarray can have negative sum |
| goal > 0 | Both atMost(goal) and atMost(goal - 1) are computed via the sliding window and subtracted |

### Code walkthrough

- atMost is a self-contained helper reused for both the goal and goal - 1 calls, keeping the logic in one place.
- The negative-limit guard (limit < 0 returns 0) handles the goal = 0 edge case cleanly without a separate branch elsewhere.
- subarrays accumulates (right - left + 1) at every step, which is the count of new valid subarrays ending exactly at this right endpoint.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every subarray's sum) | O(n squared) | O(1) extra | Every (start, end) pair is checked directly via its running sum |
| Optimized (atMost(goal) - atMost(goal-1) via sliding window) | O(n) | O(1) extra | Two linear sliding window passes, each counting an easier "at most" target |

---

## 11. Key Takeaways

The atMost(k) - atMost(k-1) reduction is a broadly reusable technique whenever "exactly k" is hard to count directly with a sliding window, but "at most k" is straightforward due to monotonic (non-negative) sum behavior.

### Common mistakes

- Trying to slide a window directly toward an exact sum target, which doesn't work cleanly since growing or shrinking the window can both overshoot and undershoot an exact value.
- Forgetting the goal = 0 edge case, where atMost(goal - 1) = atMost(-1) must be explicitly handled as 0, not computed by the general sliding window logic.
- Adding just 1 instead of (right - left + 1) when counting valid subarrays for a given right endpoint, which undercounts by ignoring all the shorter valid subarrays ending at the same point.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| goal = 0 | Counts only subarrays made entirely of zeros |
| goal = nums.length | At most one subarray (the entire array, if it's all ones) can qualify |
| nums is all zeros and goal = 0 | Every possible non-empty subarray counts, giving n*(n+1)/2 total |

### Interview tips

- State the atMost(k) - atMost(k-1) reduction explicitly before coding, since it's the crucial insight that turns an awkward exact-sum count into two easy monotonic counts.

> **If The Interviewer Says This, Think This**
> 
> "Count subarrays with sum EXACTLY equal to some target, over non-negative elements" points toward computing atMost(target) - atMost(target - 1), each via a straightforward variable-size sliding window.

### Interview Follow-up Questions

- How would this work if nums could contain negative numbers? The monotonic sliding window for atMost breaks down entirely with negatives; a prefix-sum-plus-hashmap approach would be needed instead.
- How would you count subarrays with sum in a RANGE [lo, hi] instead of exactly one value? Compute atMost(hi) - atMost(lo - 1) directly, generalizing the same technique.
- Could this be solved with a single pass instead of two atMost calls? Yes, using a prefix-sum-count hashmap (tracking how many prefixes have each running sum), similar to Subarray Sum Equals K, though the sliding window version here is simpler to reason about for a binary array.

### Pattern Connections

- The atMost(k) - atMost(k-1) technique, reusable for any "exact count" problem over non-negative elements that reduces to a monotonic "at most" sliding window, similar in spirit to how Subarrays with K Different Integers counts exact distinct-value targets.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (atMost(goal) - atMost(goal-1)): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** atMost(k) - atMost(k-1) exact-count reduction, using a variable-size sliding window for each "at most" count
- **Core Idea:** Counting subarrays with sum exactly goal equals counting those with sum at most goal, minus those with sum at most (goal - 1)
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Non-negative elements make "at most" sums monotonic and sliding-window-friendly, even though "exactly" sums are not
- **Interview Difficulty:** Medium
- **One-line memory trick:** atMost(goal) minus atMost(goal - 1) equals exactly goal

---

# Practice in the code editor

## Problem

Given a binary array nums and an integer goal, return the number of non-empty subarrays with a sum goal.

A subarray is a contiguous part of the array.

Two subarrays are different if they start or end at different positions, even if they contain the same values. Because every element is 0 or 1, the sum of a subarray is the number of 1s in it. When goal is 0, the answer counts the subarrays made only of zeros, and every run of z consecutive zeros contributes z * (z + 1) / 2 of them. The answer can be larger than n, up to about n * (n + 1) / 2.

Input format: the first line contains two integers n and goal, where n is the length of nums. The second line contains the n binary values of nums separated by spaces.

Output format: print a single integer, the number of non-empty subarrays whose sum equals goal.

## Examples

**Example 1**

```
Input:  nums = [1,0,1,0,1], goal = 2
Output: 4
```

The 4 subarrays with sum 2 are [1,0,1] (indices 0 to 2), [1,0,1,0] (indices 0 to 3), [0,1,0,1] (indices 1 to 4) and [1,0,1] (indices 2 to 4).
**Example 2**

```
Input:  nums = [0,0,0,0,0], goal = 0
Output: 15
```

All 5 * 6 / 2 = 15 non-empty subarrays contain only zeros, so every one of them has sum 0.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `nums[i] is either 0 or 1`
- `0 <= goal <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Counting subarrays with sum exactly goal is hard directly, but counting subarrays with sum at most a limit is easy with a sliding window, since all elements are non-negative.

</details>

<details><summary>Hint 2</summary>

Exactly goal equals (count with sum at most goal) minus (count with sum at most goal - 1).

</details>

<details><summary>Hint 3</summary>

For each right endpoint of the at-most window, every subarray from the current left boundary to right qualifies, contributing (right - left + 1) to the count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, goal;
    cin >> n >> goal;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the count of non-empty subarrays whose sum equals exactly goal.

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
        int goal = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of non-empty subarrays whose sum equals exactly goal.
    }
}

```

**python**

```python
def main():
    n, goal = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of non-empty subarrays whose sum equals exactly goal.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, goal] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the count of non-empty subarrays whose sum equals exactly goal.

```

## Sample test cases

**Test 1**

Input:

```
5 2
1 0 1 0 1
```

Expected output:

```
4
```
**Test 2**

Input:

```
5 0
0 0 0 0 0
```

Expected output:

```
15
```

