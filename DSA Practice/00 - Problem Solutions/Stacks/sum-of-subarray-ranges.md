# Sum of Subarray Ranges

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: enumerating every subarray directly versus the monotonic stack contribution technique applied to sum(max) minus sum(min).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-subarray-ranges  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-subarray-ranges

## 1. Problem Statement

Given an integer array nums, return the SUM of all subarray ranges. The range of a subarray is the difference between its LARGEST and SMALLEST element. A subarray is a contiguous, non-empty sequence of elements.

![](../images/sum-of-subarray-ranges/1785052628010-215703257.png)

*The sum of all subarray ranges equals the sum of all subarray maximums minus the sum of all subarray minimums, each computed independently via a monotonic-stack contribution technique*

| Aspect | Detail |
|---|---|
| Input | An array of integers nums |
| Output | The sum of (max - min) over every contiguous subarray |
| Goal | Compute the total sum without explicitly enumerating every subarray, ideally in O(n) |
| Constraints | 1 <= nums.length <= 1000; -10^9 <= nums[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "range = max - min" summed over EVERY subarray | This splits cleanly into two independent sums: sum of subarray MAXIMUMS minus sum of subarray MINIMUMS |
| Each of those two sums asks "how much does each element CONTRIBUTE, across every subarray where it is the extreme?" | The classic monotonic stack "contribution technique": for each element, count exactly how many subarrays it is the min (or max) of |

---

## 3. Understand the Problem

Instead of computing each subarray's range individually and summing them, the total can be reframed: sum of subarray ranges = (sum of every subarray's maximum) minus (sum of every subarray's minimum), since subtraction distributes cleanly across the sum. Each of those two sums can then be computed independently using the well-known "how many subarrays is THIS element the extreme of" contribution technique.

> **Analogy: Tallying Total Height Differences Across Every Possible Team Photo Arrangement**
> 
> Imagine every possible contiguous GROUP of people lined up for a photo, and wanting the sum of (tallest person's height minus shortest person's height) across EVERY such group. Rather than forming every group and measuring each one directly, it is equivalent (and far easier) to separately total up "how much does the TALLEST-role contribute across all groups" and "how much does the SHORTEST-role contribute across all groups," then subtract.

![](../images/sum-of-subarray-ranges/1785052629762-998615.png)

*For each element, counting how many subarrays it starts/ends within (as the guaranteed min or max) gives its total contribution directly, without enumerating those subarrays*

---

## 4. Understand with Examples

### Example: nums = [1,3,3]

| Subarray | Max | Min | Range |
|---|---|---|---|
| [1] | 1 | 1 | 0 |
| [3] | 3 | 3 | 0 |
| [3] | 3 | 3 | 0 |
| [1,3] | 3 | 1 | 2 |
| [3,3] | 3 | 3 | 0 |
| [1,3,3] | 3 | 1 | 2 |

> **Sum**
> 
> 0+0+0+2+0+2 = 4, matching the expected answer

---

## 5. How Should We Think?

Before computing each subarray's range directly (an O(n^2) enumeration), notice that the SUM over all subarrays splits cleanly into two independent "sum of extremes" problems, each solvable in O(n) using the monotonic stack contribution technique.

> 💡 **Building the Intuition**
> 
> Observation 1: sum over all subarrays of (max - min) = (sum over all subarrays of max) - (sum over all subarrays of min), since subtraction distributes across a sum.  
>   
> Observation 2: For "sum of subarray minimums," each element nums[i] contributes nums[i] multiplied by EXACTLY how many subarrays it is the minimum of, since in every such subarray, nums[i] is counted as "the minimum" exactly once.  
>   
> Observation 3: The number of subarrays where nums[i] is the minimum equals (i - prevLess[i]) * (nextLessOrEqual[i] - i), where prevLess[i] is the nearest index to the LEFT with a STRICTLY smaller value (or -1), and nextLessOrEqual[i] is the nearest index to the RIGHT with a value <= nums[i] (or n): the LEFT boundary can be chosen freely in (prevLess[i], i], and the RIGHT boundary in [i, nextLessOrEqual[i]), independently.  
>   
> Observation 4: Both prevLess and nextLessOrEqual (and their maximum-finding mirrors) are directly computable via the SAME monotonic stack technique used throughout this category, just tracking BOUNDARY INDICES instead of resolving direct next-greater/smaller matches.  
>   
> Observation 5: The asymmetric tie-breaking (strictly-less on one side, less-or-equal on the other) is essential to avoid DOUBLE-COUNTING subarrays when duplicate values are present.

This is the monotonic stack "contribution technique": compute how many subarrays each element is the extreme of, using previous-strictly-better and next-better-or-equal boundaries, then sum each element's value times its subarray count.

---

## 6. Brute Force Solution

Directly enumerate every subarray, tracking its running minimum and maximum as it extends, and sum up each subarray's range as it is formed.

### Step by step algorithm

- For each starting index i, extend the subarray one element at a time (index j from i to n-1), updating the running min and max.
- Add the current subarray's range (max - min) to a running total at every extension.

**python**

```python
def sub_array_ranges(nums):
    n = len(nums)
    total = 0
    for i in range(n):
        mn = mx = nums[i]
        for j in range(i, n):                                              # extend the subarray one element at a time
            mn = min(mn, nums[j])
            mx = max(mx, nums[j])
            total += mx - mn                                              # this subarray's range, added directly
    return total


if __name__ == "__main__":
    print(sub_array_ranges([1, 3, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    long subArrayRanges(int[] nums) {
        int n = nums.length;
        long total = 0;
        for (int i = 0; i < n; i++) {
            int mn = nums[i], mx = nums[i];
            for (int j = i; j < n; j++) {                                            // extend the subarray one element at a time
                mn = Math.min(mn, nums[j]);
                mx = Math.max(mx, nums[j]);
                total += mx - mn;                                                        // this subarray's range, added directly
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 3, 3};
        System.out.println(solution.subArrayRanges(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long subArrayRanges(vector<int>& nums) {
    int n = nums.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {
        int mn = nums[i], mx = nums[i];
        for (int j = i; j < n; j++) {                                                    // extend the subarray one element at a time
            mn = min(mn, nums[j]);
            mx = max(mx, nums[j]);
            total += mx - mn;                                                               // this subarray's range, added directly
        }
    }
    return total;
}

int main() {
    vector<int> nums = {1, 3, 3};
    cout << subArrayRanges(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Extending the subarray one element at a time lets the running min/max be updated incrementally (O(1) per extension), rather than rescanning the whole subarray each time.
- Every subarray's range is added directly to the total the moment it is formed.

---

## 7. Analyze the Brute Force

Correctly sums every subarray's range, since it directly and completely enumerates every possible (start, end) pair.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), enumerating all O(n^2) subarrays, each processed in O(1) amortized (incremental min/max tracking).  
> **Space:** O(1) extra.

**Limitation:** O(n^2) does not scale well; splitting into "sum of max" minus "sum of min," each solved via the monotonic stack contribution technique, achieves O(n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force enumerates every subarray explicitly. Instead, compute "sum of subarray maximums" and "sum of subarray minimums" SEPARATELY, each using the monotonic stack contribution technique: for every element, find its previous strictly-better neighbor and next better-or-equal neighbor (using monotonic stacks), multiply the resulting left-choice-count by right-choice-count to get how many subarrays it is the extreme of, and multiply by its value to get its total contribution. Subtract the two sums.

Write one shared helper, parameterized by whether "better" means bigger (for max) or smaller (for min). For each element, compute prevBoundary (previous index with a strictly better value, via a forward monotonic stack pass) and nextBoundary (next index with a better-or-equal value, via a backward monotonic stack pass). Each element's contribution is nums[i] * (i - prevBoundary[i]) * (nextBoundary[i] - i). Sum these contributions for max and for min separately, then subtract.

---

## 9. Optimized Solution

Compute the sum of subarray maximums and the sum of subarray minimums independently, each via the monotonic stack contribution technique, then subtract.

### Dry run for nums = [1,3,3] (computing sum of subarray MINIMUMS)

| Index (value) | prevLess (strictly smaller, left) | nextLessEq (<=, right) | left choices | right choices | Contribution |
|---|---|---|---|---|---|
| 0 (1) | -1 (none) | 3 (none, out of bounds) | 0-(-1)=1 | 3-0=3 | 1*1*3=3 |
| 1 (3) | 0 (value 1) | 2 (value 3, equal counts) | 1-0=1 | 2-1=1 | 3*1*1=3 |
| 2 (3) | 0 (value 1) | 3 (none) | 2-0=2 | 3-2=1 | 3*2*1=6 |

> **Sum of subarray minimums**
> 
> 3+3+6 = 12

A symmetric computation for sum of subarray MAXIMUMS (using "strictly greater" and "greater-or-equal" boundaries) gives 16 for this same array. The final answer is 16 - 12 = 4, matching the expected result.

**python**

```python
def contribution_sum(nums, want_max):
    n = len(nums)
    better = (lambda a, b: a > b) if want_max else (lambda a, b: a < b)     # "better" = bigger for max, smaller for min
    prev_boundary = [-1] * n                                                # previous index with a STRICTLY better value
    next_boundary = [n] * n                                                 # next index with a better-OR-EQUAL value
    stack = []
    for i in range(n):
        while stack and not better(nums[stack[-1]], nums[i]):              # pop everything NOT strictly better than nums[i]
            stack.pop()
        prev_boundary[i] = stack[-1] if stack else -1
        stack.append(i)
    stack = []
    for i in range(n - 1, -1, -1):
        while stack and better(nums[i], nums[stack[-1]]):                  # pop everything STRICTLY worse than nums[i] (ties stay, giving <=)
            stack.pop()
        next_boundary[i] = stack[-1] if stack else n
        stack.append(i)
    total = 0
    for i in range(n):
        left = i - prev_boundary[i]                                        # choices for the subarray's LEFT edge
        right = next_boundary[i] - i                                       # choices for the subarray's RIGHT edge
        total += nums[i] * left * right                                    # nums[i] is the extreme in exactly left*right subarrays
    return total

def sub_array_ranges(nums):
    return contribution_sum(nums, True) - contribution_sum(nums, False)    # sum(max) - sum(min) over ALL subarrays


if __name__ == "__main__":
    print(sub_array_ranges([1, 3, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    long contributionSum(int[] nums, boolean wantMax) {
        int n = nums.length;
        int[] prevBoundary = new int[n];
        int[] nextBoundary = new int[n];
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            while (!stack.isEmpty() && !better(nums[stack.peek()], nums[i], wantMax)) {         // pop everything NOT strictly better than nums[i]
                stack.pop();
            }
            prevBoundary[i] = stack.isEmpty() ? -1 : stack.peek();
            stack.push(i);
        }
        stack.clear();
        for (int i = n - 1; i >= 0; i--) {
            while (!stack.isEmpty() && better(nums[i], nums[stack.peek()], wantMax)) {          // pop everything STRICTLY worse than nums[i] (ties stay, giving <=)
                stack.pop();
            }
            nextBoundary[i] = stack.isEmpty() ? n : stack.peek();
            stack.push(i);
        }
        long total = 0;
        for (int i = 0; i < n; i++) {
            long left = i - prevBoundary[i];                                                       // choices for the subarray's LEFT edge
            long right = nextBoundary[i] - i;                                                       // choices for the subarray's RIGHT edge
            total += (long) nums[i] * left * right;                                                 // nums[i] is the extreme in exactly left*right subarrays
        }
        return total;
    }

    boolean better(int a, int b, boolean wantMax) {                                                    // "better" = bigger for max, smaller for min
        return wantMax ? a > b : a < b;
    }

    long subArrayRanges(int[] nums) {
        return contributionSum(nums, true) - contributionSum(nums, false);                             // sum(max) - sum(min) over ALL subarrays
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 3, 3};
        System.out.println(solution.subArrayRanges(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool better(int a, int b, bool wantMax) {                                                             // "better" = bigger for max, smaller for min
    return wantMax ? a > b : a < b;
}

long long contributionSum(vector<int>& nums, bool wantMax) {
    int n = nums.size();
    vector<int> prevBoundary(n), nextBoundary(n);
    vector<int> stack;
    for (int i = 0; i < n; i++) {
        while (!stack.empty() && !better(nums[stack.back()], nums[i], wantMax)) {                       // pop everything NOT strictly better than nums[i]
            stack.pop_back();
        }
        prevBoundary[i] = stack.empty() ? -1 : stack.back();
        stack.push_back(i);
    }
    stack.clear();
    for (int i = n - 1; i >= 0; i--) {
        while (!stack.empty() && better(nums[i], nums[stack.back()], wantMax)) {                        // pop everything STRICTLY worse than nums[i] (ties stay, giving <=)
            stack.pop_back();
        }
        nextBoundary[i] = stack.empty() ? n : stack.back();
        stack.push_back(i);
    }
    long long total = 0;
    for (int i = 0; i < n; i++) {
        long long left = i - prevBoundary[i];                                                              // choices for the subarray's LEFT edge
        long long right = nextBoundary[i] - i;                                                              // choices for the subarray's RIGHT edge
        total += (long long)nums[i] * left * right;                                                         // nums[i] is the extreme in exactly left*right subarrays
    }
    return total;
}

long long subArrayRanges(vector<int>& nums) {
    return contributionSum(nums, true) - contributionSum(nums, false);                                      // sum(max) - sum(min) over ALL subarrays
}

int main() {
    vector<int> nums = {1, 3, 3};
    cout << subArrayRanges(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since each of the four monotonic stack passes (prev/next boundaries, for both max and min) is a single linear scan.  
> **Space:** O(n), for the stacks and boundary arrays.

### Why This Works

For a fixed element at index i to be the MINIMUM of a subarray, that subarray's left edge must fall somewhere strictly after the nearest smaller element to the left (otherwise that smaller element would be included, becoming the true minimum instead), and its right edge must fall somewhere before or at the nearest value <= nums[i] to the right. Multiplying the number of valid left-edge choices by the number of valid right-edge choices gives exactly the count of subarrays where nums[i] is the minimum, and each contributes nums[i] to the total sum of minimums. Using STRICT inequality on one side and NON-STRICT on the other prevents duplicate values from being double-counted across different "minimum" claims.

| Case | What happens |
|---|---|
| Computing sum of subarray MINIMUMS | prevBoundary = previous strictly smaller index; nextBoundary = next smaller-or-equal index |
| Computing sum of subarray MAXIMUMS | prevBoundary = previous strictly bigger index; nextBoundary = next bigger-or-equal index |
| An element with duplicate values elsewhere in the array | The asymmetric tie-breaking (strict vs. non-strict) ensures it is counted as the extreme in a consistent, non-overlapping set of subarrays |

### Code walkthrough

- A single shared contributionSum helper, parameterized by "wantMax," avoids duplicating the boundary-finding logic for both the max and min computations.
- The forward pass computes prevBoundary using a monotonic stack that pops while NOT strictly better (ensuring what remains IS strictly better, or the stack is empty).
- The backward pass computes nextBoundary using a monotonic stack that pops while STRICTLY worse (allowing ties to remain, giving the "or equal" boundary).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (enumerate every subarray directly) | O(n^2) | O(1) extra | Simple and direct, but does not scale to large inputs |
| Optimized (monotonic stack contribution technique, sum(max) - sum(min)) | O(n) | O(n) | Computes each element's total contribution directly, without enumerating subarrays |

---

## 11. Key Takeaways

"Sum of X over all subarrays" problems, where X is an extreme value (min or max), can almost always be solved with the monotonic stack contribution technique: compute, for each element, exactly how many subarrays it is the extreme of, using previous-strictly-better and next-better-or-equal boundaries.

### Common mistakes

- Using the SAME tie-breaking rule (both strict, or both non-strict) on both sides, which would double-count (or under-count) subarrays containing duplicate values.
- Forgetting that "sum of ranges" splits into "sum of max minus sum of min," and instead trying to compute the range contribution directly (which does not decompose as cleanly).
- Using int instead of a wider type (long/long long) for the running totals, risking overflow given the problem's constraints on value magnitude and array length.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | The only subarray has range 0, so the answer is 0 |
| All elements equal | Every subarray's range is 0, so the answer is 0 (correctly falling out of the sum(max) - sum(min) = 0 computation) |
| All elements distinct and sorted | Every subarray's range is simply its last minus first element; the general technique still applies correctly |

### Interview tips

- Explicitly stating "range = max - min, so the total sum splits into sum(max) - sum(min)" up front is the key reframing that makes this problem tractable, before diving into the monotonic stack mechanics.

> **If The Interviewer Says This, Think This**
> 
> "Sum of [min/max/range] over ALL subarrays" points toward the monotonic stack contribution technique: count how many subarrays each element is the extreme of.

### Interview Follow-up Questions

- How does this problem directly build on Sum of Subarray Minimums? It computes that exact same sum (via the identical technique), plus its mirror-image "sum of subarray maximums," then subtracts them.
- Why is the asymmetric tie-breaking (strict on one side, non-strict on the other) necessary? Without it, a subarray containing multiple copies of the minimum (or maximum) value could be counted as having MULTIPLE different "minimum-contributing" elements, inflating the total.
- How would you adapt this to also handle a weighted variant, where each subarray's range is multiplied by its length? The same contribution technique still applies, but the per-subarray "weight" would need to be incorporated into the left*right count formula rather than a simple count.

### Pattern Connections

- A direct combination of the "sum of subarray minimums" and "sum of subarray maximums" monotonic stack contribution technique (Sum of Subarray Minimums, elsewhere in this category, is exactly one half of this same computation).

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic stack contribution technique): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic stack contribution technique, applied twice (sum of maximums minus sum of minimums)
- **Core Idea:** Sum of subarray ranges = sum(subarray max) - sum(subarray min); each of those sums is computed by counting, per element, exactly how many subarrays it is the extreme of, via previous-strictly-better and next-better-or-equal boundaries
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Range decomposes cleanly into max minus min, letting two independent, well-known contribution-technique sub-problems replace one harder combined problem
- **Interview Difficulty:** Medium
- **One-line memory trick:** sum(range) = sum(max) - sum(min); each via nums[i] * (i - prevBetter[i]) * (nextBetterEq[i] - i)

---

# Practice in the code editor

## Problem

You are given an integer array nums. The range of a subarray of nums is the difference between the largest and smallest element in the subarray.

Return the sum of all subarray ranges of nums.

A subarray is a contiguous non-empty sequence of elements within an array. A subarray of length 1 has range 0. Subarrays at different positions are counted separately. The total can be far larger than a 32-bit integer, so use 64-bit arithmetic.

Follow-up: Could you find a solution with O(n) time complexity?

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the sum of the ranges of all subarrays.

## Examples

**Example 1**

```
Input:  nums = [1,2,3]
Output: 4
```

The 6 subarrays are [1] range 0, [2] range 0, [3] range 0, [1,2] range 1, [2,3] range 1, [1,2,3] range 3 - 1 = 2. The sum of all ranges is 0 + 0 + 0 + 1 + 1 + 2 = 4.
**Example 2**

```
Input:  nums = [1,3,3]
Output: 4
```

The ranges are [1] 0, [3] 0, [3] 0, [1,3] 2, [3,3] 0, [1,3,3] 2. The sum is 4.
**Example 3**

```
Input:  nums = [4,-2,-3,4,1]
Output: 59
```

The sum of all subarray ranges of nums is 59.

## Constraints

- `1 <= nums.length <= 1000`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sum of subarray ranges = sum(subarray max) - sum(subarray min), since subtraction distributes across the sum.

</details>

<details><summary>Hint 2</summary>

For each of those two sums, use the monotonic stack contribution technique: for each element, count how many subarrays it is the extreme of.

</details>

<details><summary>Hint 3</summary>

That count is (i - prevBoundary[i]) * (nextBoundary[i] - i), using previous-strictly-better and next-better-or-equal boundaries (found via monotonic stacks) to avoid double-counting duplicates.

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
    // Return the sum of (max - min) over every contiguous subarray.
    // This equals sum(subarray max) - sum(subarray min), each computed
    // via the monotonic stack contribution technique (for each
    // element, count how many subarrays it is the extreme of). Print
    // the total.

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
        // Return the sum of (max - min) over every contiguous subarray.
        // This equals sum(subarray max) - sum(subarray min), each computed
        // via the monotonic stack contribution technique (for each
        // element, count how many subarrays it is the extreme of). Print
        // the total.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Return the sum of (max - min) over every contiguous subarray.
    # This equals sum(subarray max) - sum(subarray min), each computed
    # via the monotonic stack contribution technique (for each
    # element, count how many subarrays it is the extreme of). Print
    # the total.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Return the sum of (max - min) over every contiguous subarray.
// This equals sum(subarray max) - sum(subarray min), each computed
// via the monotonic stack contribution technique (for each
// element, count how many subarrays it is the extreme of). Print
// the total.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
```

Expected output:

```
4
```
**Test 2**

Input:

```
3
1 3 3
```

Expected output:

```
4
```
**Test 3**

Input:

```
5
4 -2 -3 4 1
```

Expected output:

```
59
```

