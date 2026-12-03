# Minimum Size Subarray Sum

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: re-extending from every start versus a single coordinated grow-and-shrink sliding window pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-size-subarray-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-size-subarray-sum

## 1. Problem Statement

Given an array of positive integers **nums** and a positive integer **target**, return the minimal length of a contiguous subarray whose sum is greater than or equal to target. If no such subarray exists, return 0.

![](../images/minimum-size-subarray-sum/1785003167265-151462809.png)

*Grow a window until it qualifies, then shrink it from the left to find the smallest valid size*

| Aspect | Detail |
|---|---|
| Input | A positive integer target and an array nums of positive integers |
| Output | The length of the shortest contiguous subarray summing to at least target, or 0 if none exists |
| Goal | Find this efficiently, without checking every possible subarray directly |
| Constraints | 1 <= target <= 10^9; 1 <= nums.length <= 10^5; 1 <= nums[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the SHORTEST subarray meeting a sum condition | A variable-size sliding window, growing and shrinking as needed |
| All values are POSITIVE | Growing the window only ever increases the sum, and shrinking only ever decreases it, so a window can be safely shrunk once it qualifies |
| Need the minimum length, not a count or a fixed size | Shrink from the left as aggressively as possible while the window still qualifies, to find the smallest valid window ending at each position |

---

## 3. Understand the Problem

Given an array of positive integers nums and a positive integer target, return the minimal length of a contiguous subarray whose sum is at least target, or 0 if no such subarray exists.

> **Analogy: Packing the Smallest Bag That Meets a Weight Requirement**
> 
> Like adding items to a bag one at a time until its total weight is finally enough, then checking whether removing items from the front still keeps it heavy enough, to find the smallest possible qualifying bag.

![](../images/minimum-size-subarray-sum/1785003170685-463895651.png)

*Add items until the bag is heavy enough, then trim from the front while it still qualifies*

---

## 4. Understand with Examples

### Example: target = 7, nums = [2, 3, 1, 2, 4, 3]

| Step | Result | Why |
|---|---|---|
| The subarray [4,3] sums to 7 | length 2 | This is the shortest subarray whose sum reaches at least 7 |
| Answer | 2 | No length-1 subarray reaches a sum of 7, since the largest single element is only 4 |

### Example: target = 4, nums = [1, 4, 4]

| Step | Result | Why |
|---|---|---|
| The single element 4 (at index 1 or 2) already reaches the target | length 1 | A length-1 subarray is the shortest possible non-empty subarray |
| Answer | 1 | No shorter subarray is possible than length 1 |

### Edge case: target = 11, nums = [1,1,1,1,1,1,1,1]

The total sum of the entire array is only 8, which never reaches the target of 11, so no qualifying subarray exists at all, and the answer is 0.

---

## 5. How Should We Think?

Before checking every possible subarray directly, notice that every value in nums is positive, a detail that unlocks a much faster approach.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every element is positive, extending a subarray to the right can only ever increase its sum, and shrinking it from the left can only ever decrease its sum. Sums move in a single, predictable direction as the window changes.  
>   
> Observation 2: This means once a window's sum reaches at least target, shrinking it from the left is always safe to attempt, since you can immediately tell whether it still qualifies.  
>   
> Observation 3: Grow a window from the right, one element at a time. The moment its sum reaches target, shrink from the left as much as possible while it still qualifies, recording the shortest such window found.  
>   
> Observation 4: Since each position is added to the window exactly once and removed at most once, the entire process runs in a single pass, touching each element a constant number of times overall.  
>   
> Whenever a problem needs the shortest (or longest) subarray satisfying a sum-based condition, and every value is positive, a variable-size sliding window that grows and shrinks in one coordinated pass is almost always the fastest approach.

This "grow until valid, then shrink while still valid" strategy is the standard shape of every variable-size sliding window problem.

---

## 6. Brute Force Solution

For every possible starting position, extend the subarray to the right until its sum reaches target, then record its length.

### Step by step algorithm

- For every possible starting position, extend the subarray one element at a time, maintaining a running total.
- The moment the running total reaches target, record the current length and stop extending from this particular start, since extending further would only produce a longer, not shorter, subarray from this start.

**python**

```python
def min_sub_array_len(target, nums):
    n = len(nums)
    min_len = float("inf")
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]                                          # extend the subarray by one element
            if total >= target:
                min_len = min(min_len, end - start + 1)
                break                                                     # no need to extend this start further
    return 0 if min_len == float("inf") else min_len


if __name__ == "__main__":
    print(min_sub_array_len(7, [2, 3, 1, 2, 4, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    int minSubArrayLen(int target, int[] nums) {
        int n = nums.length;
        int minLen = Integer.MAX_VALUE;
        for (int start = 0; start < n; start++) {
            long total = 0;
            for (int end = start; end < n; end++) {
                total += nums[end];                                            // extend the subarray by one element
                if (total >= target) {
                    minLen = Math.min(minLen, end - start + 1);
                    break;                                                        // no need to extend this start further
                }
            }
        }
        return minLen == Integer.MAX_VALUE ? 0 : minLen;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minSubArrayLen(7, new int[]{2, 3, 1, 2, 4, 3}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSubArrayLen(int target, vector<int>& nums) {
    int n = (int)nums.size();
    int minLen = INT_MAX;
    for (int start = 0; start < n; start++) {
        long long total = 0;
        for (int end = start; end < n; end++) {
            total += nums[end];                                              // extend the subarray by one element
            if (total >= target) {
                minLen = min(minLen, end - start + 1);
                break;                                                          // no need to extend this start further
            }
        }
    }
    return minLen == INT_MAX ? 0 : minLen;
}

int main() {
    vector<int> nums = {2, 3, 1, 2, 4, 3};
    cout << minSubArrayLen(7, nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop breaks immediately once a qualifying subarray is found for the current start, since any longer subarray from that same start can never be shorter, and thus never beats the current candidate.
- A running total is maintained incrementally within each start's inner loop, rather than resumming from scratch at every single end position.
- min_len starts at infinity so that any real qualifying length found will correctly replace it, and stays at infinity (mapped to 0) only if truly nothing qualifies.

---

## 7. Analyze the Brute Force

Every possible starting position is checked directly, extending until the target is reached, so the correct minimum length is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can extend up to n elements.  
> **Space:** O(1) extra.

**Limitation:** restarting the running total from scratch at every new starting position ignores that the array's positivity guarantees a much more efficient, coordinated single-pass approach.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats every starting position independently, discarding useful information between them. But because every value is positive, a single running window can be grown and shrunk together in one coordinated pass: grow the window from the right until its sum reaches target, then greedily shrink it from the left for as long as it keeps qualifying, recording the shortest length seen at each point. Since the left pointer only ever moves forward and never resets, the total amount of work across the entire pass stays linear.

Maintain a window with a left and right boundary. Grow the window by advancing right and adding to a running sum. Whenever the running sum reaches target, repeatedly shrink from the left (removing from the running sum and advancing left) while the window still qualifies, recording the shortest qualifying length seen.

---

## 9. Optimized Solution

Grow the window from the right, and greedily shrink it from the left whenever it still qualifies.

### Dry run for target = 7, nums = [2, 3, 1, 2, 4, 3]

| right | Added | Sum after add | Shrink action | Why |
|---|---|---|---|---|
| 0 | 2 | 2 | None | Sum 2 is below target 7, keep growing |
| 1 | 3 | 5 | None | Sum 5 is still below target 7, keep growing |
| 2 | 1 | 6 | None | Sum 6 is still below target 7, keep growing |
| 3 | 2 | 8 | Window [0,3] qualifies (length 4); remove nums[0]=2, sum becomes 6, left moves to 1 | Sum 8 reaches target, so record length 4 before shrinking; after removing nums[0], sum 6 no longer qualifies, so shrinking stops |
| 4 | 4 | 10 | Window [1,4] qualifies (length 4); remove nums[1]=3, sum becomes 7, left moves to 2. Window [2,4] still qualifies (length 3); remove nums[2]=1, sum becomes 6, left moves to 3 | Sum 10 reaches target twice in a row as the window shrinks, recording lengths 4 then 3, the new best |
| 5 | 3 | 9 | Window [3,5] qualifies (length 3); remove nums[3]=2, sum becomes 7, left moves to 4. Window [4,5] still qualifies (length 2); remove nums[4]=4, sum becomes 3, left moves to 5 | Sum 9 reaches target twice in a row as the window shrinks, recording lengths 3 then 2, the final best answer |

**python**

```python
def min_sub_array_len(target, nums):
    left = 0
    total = 0
    min_len = float("inf")
    for right in range(len(nums)):
        total += nums[right]                                             # grow the window from the right
        while total >= target:
            min_len = min(min_len, right - left + 1)                        # this window qualifies, record its length
            total -= nums[left]                                             # shrink from the left, it might still qualify
            left += 1
    return 0 if min_len == float("inf") else min_len


if __name__ == "__main__":
    print(min_sub_array_len(7, [2, 3, 1, 2, 4, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    int minSubArrayLen(int target, int[] nums) {
        int left = 0;
        long total = 0;
        int minLen = Integer.MAX_VALUE;
        for (int right = 0; right < nums.length; right++) {
            total += nums[right];                                               // grow the window from the right
            while (total >= target) {
                minLen = Math.min(minLen, right - left + 1);                       // this window qualifies, record its length
                total -= nums[left];                                               // shrink from the left, it might still qualify
                left++;
            }
        }
        return minLen == Integer.MAX_VALUE ? 0 : minLen;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minSubArrayLen(7, new int[]{2, 3, 1, 2, 4, 3}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSubArrayLen(int target, vector<int>& nums) {
    int left = 0;
    long long total = 0;
    int minLen = INT_MAX;
    for (int right = 0; right < (int)nums.size(); right++) {
        total += nums[right];                                                 // grow the window from the right
        while (total >= target) {
            minLen = min(minLen, right - left + 1);                             // this window qualifies, record its length
            total -= nums[left];                                                 // shrink from the left, it might still qualify
            left++;
        }
    }
    return minLen == INT_MAX ? 0 : minLen;
}

int main() {
    vector<int> nums = {2, 3, 1, 2, 4, 3};
    cout << minSubArrayLen(7, nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since left and right each advance forward at most n times total across the whole pass.  
> **Space:** O(1) extra.

### Why This Works

Because every value in nums is positive, the running sum increases monotonically whenever right advances and decreases monotonically whenever left advances. This monotonic behavior guarantees that once a window qualifies (sum at least target), shrinking it from the left is always a safe, well-defined operation: the sum only decreases, and the process of shrinking naturally finds the smallest qualifying window ending at the current right position, before the window is grown further.

| Case | What happens |
|---|---|
| Running sum is still below target | Keep growing the window by advancing right |
| Running sum reaches or exceeds target | Record the current length, then shrink from the left while the window still qualifies, recording each shorter qualifying length along the way |

### Code walkthrough

- The right pointer drives a single outer loop, always advancing forward and never resetting.
- The inner while loop shrinks the window from the left for as long as it still qualifies, updating the best length at every valid shrink, which is what correctly finds the minimum length ending at the current right position.
- Because left only ever moves forward and never backward, the total number of shrink operations across the entire run is bounded by n, keeping the overall algorithm linear.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extend from every start) | O(n squared) | O(1) extra | Each starting position independently re-extends, discarding shared work |
| Optimized (variable-size sliding window) | O(n) | O(1) extra | A single coordinated pass; left and right pointers each move forward at most n times total |

---

## 11. Key Takeaways

When every value in an array is positive and a problem asks for the shortest (or longest) subarray meeting a sum-based condition, a variable-size sliding window that grows and shrinks together in one pass is almost always the right tool.

### Common mistakes

- Using a fixed-size window instead of a variable-size one, when the problem is actually asking for the best possible LENGTH, not a specific fixed length.
- Forgetting that positivity is what makes shrinking safe; this exact technique would not directly work if nums could contain negative numbers, since the sum would no longer change monotonically.
- Not correctly mapping "no qualifying window found" (an initial sentinel value like infinity) back to the required output of 0.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| No subarray ever reaches target (total sum of nums is too small) | Correctly returns 0, since the sentinel minimum length is never updated |
| A single element already meets or exceeds target | Correctly returns 1, the shortest possible non-empty subarray length |

### Interview tips

- Explicitly point out that the array's positivity is what justifies safely shrinking the window, since this is the key insight an interviewer is listening for.

> **If The Interviewer Says This, Think This**
> 
> "Find the shortest (or longest) subarray meeting a sum condition, with all positive values" points toward a variable-size sliding window: grow from the right, shrink from the left whenever the window still qualifies.

### Interview Follow-up Questions

- How would this change if nums could contain negative numbers? The sliding window approach would break, since shrinking would no longer reliably decrease the sum; a prefix-sum-based approach (potentially with a monotonic deque) would be needed instead.
- How would you find the total COUNT of qualifying subarrays, rather than just the shortest one? A similar sliding window could count how many subarrays ending at each right position qualify, summing these counts.
- What if you needed the LONGEST subarray with sum at MOST some target, instead of the shortest with sum at LEAST some target? The same sliding window shape applies, just with the growth and shrink conditions flipped.

### Pattern Connections

- The same "grow until valid, shrink while still valid" shape appears throughout this category, such as in Longest Repeating Character Replacement and Max Consecutive Ones III, just with different validity conditions.
- Contrasts with fixed-size sliding window problems (like Maximum Average Subarray I), where the window size itself never changes.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (variable-size sliding window): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window, growing from the right and greedily shrinking from the left once valid
- **Core Idea:** Since all values are positive, the window's sum changes monotonically, making it safe to shrink from the left as soon as the window qualifies
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Positivity guarantees the sum only ever increases when growing and only ever decreases when shrinking, which is what makes a coordinated single-pass window valid
- **Interview Difficulty:** Medium
- **One-line memory trick:** Grow until it is heavy enough, then trim from the front while it still is

---

# Practice in the code editor

## Problem

Given an array of positive integers nums and a positive integer target, return the minimal length of a subarray whose sum is greater than or equal to target. If there is no such subarray, return 0 instead.

A subarray is a contiguous non-empty sequence of elements within the array. The sum of the chosen subarray only needs to reach target; it may be larger than target.

Because every element is positive, making a subarray longer never decreases its sum. If even the sum of the whole array is smaller than target, no subarray qualifies and the answer is 0.

Follow up: If you have figured out the O(n) solution, try coding another solution of which the time complexity is O(n log(n)).

Input format: The first line contains two integers n and target, where n is the length of nums. The second line contains n space-separated positive integers, the elements of nums.

Output format: Print a single integer: the minimal length of a subarray with sum at least target, or 0 if no such subarray exists.

## Examples

**Example 1**

```
Input:  target = 7, nums = [2,3,1,2,4,3]
Output: 2
```

The subarray [4,3] has sum 7, which reaches the target, and has length 2. No single element is 7 or more, so a length of 1 is impossible and 2 is the minimal length.
**Example 2**

```
Input:  target = 4, nums = [1,4,4]
Output: 1
```

The single element subarray [4] already has sum 4 >= 4, so the answer is 1.
**Example 3**

```
Input:  target = 11, nums = [1,1,1,1,1,1,1,1]
Output: 0
```

The whole array sums to only 8, which is less than 11, so no subarray can reach the target and the answer is 0.

## Constraints

- `1 <= target <= 10^9`
- `1 <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Since every value is positive, growing a window can only increase its sum, and shrinking it can only decrease its sum.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right by adding elements, and the moment its sum reaches target, shrink it from the left for as long as it still qualifies, recording the shortest length seen.

</details>

<details><summary>Hint 3</summary>

Because the left pointer only ever advances forward, the total work across the whole scan stays linear.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long target;
    cin >> n >> target;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the minimal length of a contiguous subarray whose sum is at
    // least target, or 0 if no such subarray exists.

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
        long target = sc.nextLong();
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the minimal length of a contiguous subarray whose sum is at
        // least target, or 0 if no such subarray exists.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimal length of a contiguous subarray whose sum is at
    # least target, or 0 if no such subarray exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimal length of a contiguous subarray whose sum is at
// least target, or 0 if no such subarray exists.

```

## Sample test cases

**Test 1**

Input:

```
6 7
2 3 1 2 4 3
```

Expected output:

```
2
```
**Test 2**

Input:

```
3 4
1 4 4
```

Expected output:

```
1
```
**Test 3**

Input:

```
8 11
1 1 1 1 1 1 1 1
```

Expected output:

```
0
```

