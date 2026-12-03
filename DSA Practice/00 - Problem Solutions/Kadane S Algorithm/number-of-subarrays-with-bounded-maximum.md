# Number of Subarrays with Bounded Maximum

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: tracking a running maximum per subarray versus the atMost(right) - atMost(left-1) reduction using run-length counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-subarrays-with-bounded-maximum  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-subarrays-with-bounded-maximum

## 1. Problem Statement

Given an integer array **nums** and two integers **left** and **right**, return the number of contiguous, non-empty subarrays whose maximum element falls within the inclusive range [left, right].

![](../images/number-of-subarrays-with-bounded-maximum/1785012043721-113340654.png)

*Count subarrays with max <= right, minus those with max <= left - 1, to isolate the range*

| Aspect | Detail |
|---|---|
| Input | An integer array nums, and integers left and right (the inclusive bound range for the subarray's maximum) |
| Output | The count of non-empty contiguous subarrays whose maximum element lies within [left, right] |
| Goal | Find this count in a linear pass (or two), without checking every possible subarray individually |
| Constraints | 1 <= nums.length <= 10^5; 0 <= nums[i] <= 10^9; 0 <= left <= right <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the COUNT of subarrays whose maximum falls in a RANGE | Reframe "max in [left, right]" as "max <= right" minus "max <= left - 1", the same atMost(k) - atMost(k-1) reduction used in Binary Subarrays with Sum |
| "Max <= bound" is easy to count via runs of qualifying elements | Track a run length of consecutive elements all <= bound; every new qualifying element adds exactly (run length) new valid subarrays ending there |
| An element exceeding the bound invalidates every subarray spanning across it | The run resets completely to 0 the moment a too-large element is encountered |

---

## 3. Understand the Problem

Given nums, left, and right, count how many contiguous, non-empty subarrays have their maximum element somewhere within the inclusive range [left, right].

> **Analogy: Counting Stretches of a Fence Within a Height Range**
> 
> Like inspecting a long fence made of vertical slats of varying heights and counting every contiguous stretch whose TALLEST slat falls within an allowed height range. It's easier to first count every stretch whose tallest slat is at most the range's upper bound, then separately count every stretch whose tallest slat is at most JUST BELOW the range's lower bound, and subtract: what remains is exactly the stretches whose tallest slat falls inside the desired range.

![](../images/number-of-subarrays-with-bounded-maximum/1785012045437-268513276.png)

*Every new qualifying element extends the run, contributing exactly its run length in new valid subarrays*

---

## 4. Understand with Examples

### Example: nums = [2,1,4,3], left = 2, right = 3

| Step | Result | Why |
|---|---|---|
| Subarrays with max  4 total (using the run-length counting trick, not enumeration) | countAtMost(3) = 4 | Every subarray whose maximum is at most 3 |
| Subarrays with max  1 total | countAtMost(1) = 1 | Only the single-element subarray [1] has its maximum at most 1 |
| Answer | 3 | 4 - 1 = 3: the qualifying subarrays are [2], [2,1], and [3], each with max in [2,3] |

### Example: nums = [2,9,2,5,6], left = 2, right = 8

| Step | Result | Why |
|---|---|---|
| Subarrays with max <= 8: several short stretches, excluding any subarray touching the 9 | countAtMost(8) computed via run-length tracking | The 9 breaks any potential run immediately |
| Subarrays with max <= 1 (left - 1 = 1): none, since every element is at least 2 | countAtMost(1) = 0 | No element in nums is small enough to ever qualify |
| Answer | 7 | countAtMost(8) - countAtMost(1) = 7 - 0 = 7 |

---

## 5. How Should We Think?

Before checking every subarray's maximum directly, notice that counting "max <= bound" subarrays can be done very efficiently by tracking runs, and that the target range reduces to two such counts subtracted.

> 💡 **Building the Intuition**
> 
> Observation 1: "Maximum falls in [left, right]" is exactly "(maximum <= right)" minus "(maximum <= left - 1)", the same atMost(k) - atMost(k-1) reduction used for exact-sum counting problems, applied here to a maximum-value condition instead of a sum condition.  
>   
> Observation 2: Counting "subarrays with max <= bound" doesn't require tracking an actual running maximum per subarray. Instead, track the length of the current unbroken RUN of consecutive elements that are all <= bound.  
>   
> Observation 3: Every time the run extends by one more qualifying element, exactly (current run length) NEW valid subarrays are created: one ending here of length 1, one of length 2, and so on, up to the full run length, since every subarray fully contained within the current run automatically has max <= bound.  
>   
> Observation 4: The moment an element exceeds bound, no subarray can span across it, so the run resets completely to 0.  
>   
> Recognizing that counting "at most" subarrays reduces to simple run-length bookkeeping (rather than tracking an actual running maximum) is what makes both required counts computable in a single linear pass each.

This is the atMost(k) - atMost(k-1) reduction (as seen in Binary Subarrays with Sum), paired with a run-length counting technique specifically suited to "maximum stays within a bound" conditions.

---

## 6. Brute Force Solution

For every possible starting index, extend forward, tracking the running maximum directly, and check whether it falls within [left, right] at every step.

### Step by step algorithm

- For every possible starting index, walk forward, updating a running maximum as each new element is included.
- At every step, check whether the running maximum falls within [left, right], incrementing the count if so.

**python**

```python
def num_subarray_bounded_max(nums, left, right):
    n = len(nums)
    count = 0
    for start in range(n):
        current_max = 0
        for end in range(start, n):
            current_max = max(current_max, nums[end])                      # extend the subarray by one and track its running maximum directly
            if left <= current_max <= right:
                count += 1
    return count


if __name__ == "__main__":
    print(num_subarray_bounded_max([2, 1, 4, 3], 2, 3))
```

**java**

```java
import java.util.*;

public class Main {
    int numSubarrayBoundedMax(int[] nums, int left, int right) {
        int n = nums.length;
        int count = 0;
        for (int start = 0; start < n; start++) {
            int currentMax = 0;
            for (int end = start; end < n; end++) {
                currentMax = Math.max(currentMax, nums[end]);                     // extend the subarray by one and track its running maximum directly
                if (currentMax >= left && currentMax <= right) count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numSubarrayBoundedMax(new int[]{2, 1, 4, 3}, 2, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubarrayBoundedMax(vector<int>& nums, int left, int right) {
    int n = (int)nums.size();
    int count = 0;
    for (int start = 0; start < n; start++) {
        int currentMax = 0;
        for (int end = start; end < n; end++) {
            currentMax = max(currentMax, nums[end]);                          // extend the subarray by one and track its running maximum directly
            if (currentMax >= left && currentMax <= right) count++;
        }
    }
    return count;
}

int main() {
    vector<int> nums = {2, 1, 4, 3};
    cout << numSubarrayBoundedMax(nums, 2, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh running maximum is used for every starting position, since each independent walk tracks its own subarray's maximum.
- The running maximum only ever increases as the subarray grows (never decreases), since max() only ever keeps the larger value.
- count increments at every step where the current running maximum satisfies the range condition, regardless of prior steps.

---

## 7. Analyze the Brute Force

Every possible subarray's maximum is checked directly, so the correct count is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n starting positions walks forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** tracking an actual running maximum for every starting position ignores that "max <= bound" subarrays can be counted directly and far more cheaply using simple run-length bookkeeping, without ever needing to know the exact maximum value of any subarray.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force tracks an actual running maximum for every starting position. Instead, define countAtMost(bound), which counts subarrays with max <= bound using only a running RUN LENGTH: increment the run whenever the current element is <= bound (adding the run length to the total, since every subarray ending here within the run qualifies), and reset the run to 0 the moment an element exceeds bound. The final answer is countAtMost(right) - countAtMost(left - 1).

Implement countAtMost(bound) as a single pass: maintain run, incrementing it when the current element is <= bound and adding it to a running total each time, or resetting it to 0 when the current element exceeds bound. The final answer is countAtMost(right) minus countAtMost(left - 1).

---

## 9. Optimized Solution

Compute countAtMost(right) and countAtMost(left - 1) using run-length tracking, then subtract.

### Dry run for nums = [2,1,4,3]: countAtMost(right=3)

| x | x <= 3? | run | total (running count) |
|---|---|---|---|
| 2 | Yes | 1 | 1 |
| 1 | Yes | 2 | 3 |
| 4 | No, run resets | 0 | 3 |
| 3 | Yes | 1 | 4 |

### Dry run for nums = [2,1,4,3]: countAtMost(left-1=1)

| x | x <= 1? | run | total (running count) |
|---|---|---|---|
| 2 | No, run resets | 0 | 0 |
| 1 | Yes | 1 | 1 |
| 4 | No, run resets | 0 | 1 |
| 3 | No, run resets | 0 | 1 |

> **Final answer**
> 
> countAtMost(3) - countAtMost(1) = 4 - 1 = 3, matching the expected answer.

**python**

```python
def num_subarray_bounded_max(nums, left, right):
    def count_at_most(bound):
        total = 0
        run = 0                                                            # length of the current run of elements all <= bound, ending here
        for x in nums:
            if x <= bound:
                run += 1                                                   # this element extends the qualifying run
            else:
                run = 0                                                    # this element is too large; the run breaks completely
            total += run                                                   # every subarray ending here, within the current run, has max <= bound
        return total

    return count_at_most(right) - count_at_most(left - 1)                  # max in [left, right] = (max <= right) minus (max <= left - 1)


if __name__ == "__main__":
    print(num_subarray_bounded_max([2, 1, 4, 3], 2, 3))
```

**java**

```java
import java.util.*;

public class Main {
    int countAtMost(int[] nums, int bound) {
        int total = 0;
        int run = 0;                                                              // length of the current run of elements all <= bound, ending here
        for (int x : nums) {
            if (x <= bound) {
                run++;                                                              // this element extends the qualifying run
            } else {
                run = 0;                                                            // this element is too large; the run breaks completely
            }
            total += run;                                                           // every subarray ending here, within the current run, has max <= bound
        }
        return total;
    }

    int numSubarrayBoundedMax(int[] nums, int left, int right) {
        return countAtMost(nums, right) - countAtMost(nums, left - 1);              // max in [left, right] = (max <= right) minus (max <= left - 1)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numSubarrayBoundedMax(new int[]{2, 1, 4, 3}, 2, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countAtMost(vector<int>& nums, int bound) {
    int total = 0;
    int run = 0;                                                                // length of the current run of elements all <= bound, ending here
    for (int x : nums) {
        if (x <= bound) {
            run++;                                                                // this element extends the qualifying run
        } else {
            run = 0;                                                              // this element is too large; the run breaks completely
        }
        total += run;                                                             // every subarray ending here, within the current run, has max <= bound
    }
    return total;
}

int numSubarrayBoundedMax(vector<int>& nums, int left, int right) {
    return countAtMost(nums, right) - countAtMost(nums, left - 1);                 // max in [left, right] = (max <= right) minus (max <= left - 1)
}

int main() {
    vector<int> nums = {2, 1, 4, 3};
    cout << numSubarrayBoundedMax(nums, 2, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since countAtMost runs a single linear pass, and it's called exactly twice.  
> **Space:** O(1) extra.

### Why This Works

Within any unbroken run of consecutive elements all <= bound, EVERY contiguous sub-stretch of that run automatically has max <= bound too, since every element in it individually satisfies the bound. A run of length L ending at the current position contributes exactly L new valid subarrays ending here (of lengths 1 through L), which is exactly what adding the current run length to the total captures. The moment an element exceeds bound, no subarray can span across it, so the run must reset completely.

| Case | What happens |
|---|---|
| Current element <= bound | Extend the run by 1, and add the new run length to the running total |
| Current element > bound | Reset the run to 0; no subarray ending here can have max <= bound |

### Code walkthrough

- countAtMost is a single reusable helper, called with two different bound values (right, then left - 1).
- run tracks only a LENGTH, never an actual maximum value, since the bound comparison alone is sufficient to determine validity.
- total accumulates the run length at every qualifying step, correctly counting every new subarray introduced by extending the run by one more position.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (track running maximum per subarray) | O(n squared) | O(1) extra | Every (start, end) pair is checked directly via an actual running maximum |
| Optimized (atMost(right) - atMost(left-1) via run-length counting) | O(n) | O(1) extra | Two linear passes, each counting subarrays via simple run-length bookkeeping |

---

## 11. Key Takeaways

The atMost(k) - atMost(k-1) reduction generalizes beyond exact-sum problems (as in Binary Subarrays with Sum) to any "value falls in a range" counting problem, and "max <= bound" specifically reduces to simple run-length bookkeeping rather than tracking an actual maximum.

### Common mistakes

- Tracking an actual running maximum value instead of just a run LENGTH, which works but is an unnecessary complication once the run-length trick is recognized.
- Forgetting that countAtMost(left - 1), not countAtMost(left), is the correct second term, since the range [left, right] is inclusive on both ends.
- Miscounting the contribution of a run: it's the run length ADDED to the total at each step (representing every new subarray ending at the current position), not just 1 added per qualifying element.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| left = 0 | left - 1 = -1, and countAtMost(-1) is naturally 0, since no element can ever be <= -1 (assuming non-negative array values) |
| Every element in nums falls within [left, right] | The answer equals the total number of possible non-empty subarrays, n*(n+1)/2 |
| No element in nums falls within [left, right] | The answer is 0 |

### Interview tips

- Explicitly state the atMost(k) - atMost(k-1) reduction and connect it to Binary Subarrays with Sum's identical technique, since recognizing this reusable reduction (applied to a different underlying condition) demonstrates strong pattern transfer.

> **If The Interviewer Says This, Think This**
> 
> "Count subarrays whose maximum (or minimum, or any monotonic property) falls within a RANGE" points toward the atMost(k) - atMost(k-1) reduction, with the "at most" count computed via whatever technique (run-length tracking, sliding window, etc.) fits that specific condition.

### Interview Follow-up Questions

- How would you count subarrays whose MINIMUM (not maximum) falls in a range? The same atMost(k) - atMost(k-1) structure applies, but "at most" would need to become "at least" (or the bound direction flipped), requiring a mirrored run-length technique.
- How would you find the actual longest or shortest such subarray, not just the count? A different tracking approach (recording start/end indices of runs) would be needed instead of just accumulating a count.
- Could this be solved with a monotonic stack instead? Yes, a monotonic stack can also count subarrays by maximum value in various ways, though the run-length technique here is simpler for this specific "count all such subarrays" formulation.

### Pattern Connections

- The atMost(k) - atMost(k-1) reduction, shared with Binary Subarrays with Sum, applied here to a maximum-value bound instead of a sum, combined with a run-length counting technique specific to "all elements below a bound" conditions.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (atMost(right) - atMost(left-1)): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** atMost(k) - atMost(k-1) exact-range reduction, using run-length counting for each "at most" pass
- **Core Idea:** Counting subarrays with max in [left, right] equals counting those with max <= right, minus those with max <= left - 1
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** "Max <= bound" subarrays can be counted via simple run-length bookkeeping, since every sub-stretch of a qualifying run automatically qualifies too
- **Interview Difficulty:** Medium
- **One-line memory trick:** countAtMost(right) - countAtMost(left - 1), where countAtMost tracks a run length

---

# Practice in the code editor

## Problem

Given an integer array nums and two integers left and right, return the number of contiguous non-empty subarrays such that the value of the maximum array element in that subarray is in the range [left, right].

A subarray is a contiguous, non-empty sequence of elements of nums. Two subarrays are different if they start or end at different indices, even when they contain the same values. A subarray is counted when its largest element m satisfies left <= m <= right.

A subarray that contains any element greater than right can never be counted. A subarray whose elements are all smaller than left is not counted either, because its maximum is below the range.

The test cases are generated so that the answer will fit in a 32-bit integer.

Input format: The first line contains three integers n, left and right, where n is the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print a single integer, the number of subarrays whose maximum lies in [left, right].

## Examples

**Example 1**

```
Input:  nums = [2,1,4,3], left = 2, right = 3
Output: 3
```

There are three subarrays that meet the requirements: [2], [2,1] and [3]. Subarray [1] has maximum 1, which is below 2, and every subarray containing 4 has a maximum above 3.
**Example 2**

```
Input:  nums = [2,9,2,5,6], left = 2, right = 8
Output: 7
```

Any subarray containing 9 is excluded. To the left of 9 only [2] remains, and it counts. To the right of 9 the part [2,5,6] has 6 subarrays: [2], [5], [6], [2,5], [5,6] and [2,5,6], and each has its maximum between 2 and 8. In total 1 + 6 = 7.

## Constraints

- `1 <= nums.length <= 10^5`
- `0 <= nums[i] <= 10^9`
- `0 <= left <= right <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Max in [left, right] equals (count with max <= right) minus (count with max <= left - 1).

</details>

<details><summary>Hint 2</summary>

Counting subarrays with max <= bound doesn't require tracking an actual maximum; track a run length of consecutive elements all <= bound instead.

</details>

<details><summary>Hint 3</summary>

Each time the run extends by one qualifying element, add the new run length to the total, since every subarray ending here within the run automatically qualifies; a too-large element resets the run to 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, left, right;
    cin >> n >> left >> right;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the count of non-empty subarrays whose maximum element falls
    // within the inclusive range [left, right].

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
        int left = sc.nextInt();
        int right = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of non-empty subarrays whose maximum element falls
        // within the inclusive range [left, right].
    }
}

```

**python**

```python
def main():
    n, left, right = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of non-empty subarrays whose maximum element falls
    # within the inclusive range [left, right].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, left, right] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the count of non-empty subarrays whose maximum element falls
// within the inclusive range [left, right].

```

## Sample test cases

**Test 1**

Input:

```
4 2 3
2 1 4 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
5 2 8
2 9 2 5 6
```

Expected output:

```
7
```

