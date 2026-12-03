# Sliding Window Maximum

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, sliding-window, deque · Category: Arrays

> Brute force to optimized: rescanning every window versus a monotonic decreasing deque.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sliding-window-maximum  
Code editor: https://algorithmxlr8.io/solve-dsa/sliding-window-maximum

## 1. Problem Statement

**Problem Summary:** Given an array nums and a window size k, a window of size k slides from the very left of the array to the very right, one position at a time. Return the maximum value inside the window at every position it stops at.

![](../images/sliding-window-maximum/1784799316159-306397467.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the maximum value inside a size k window as it slides one step at a time across nums. |
| Input | nums, an array of n integers, and k, the fixed window size. |
| Output | An array of n minus k plus 1 integers, the maximum for every window position. |
| Constraints | 1 <= k <= nums.length <= 100000, values can be negative, zero, or positive. |
| Requirements | The ideal solution avoids rescanning all k elements at every window position. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A monotonic decreasing deque of indices, keeping the current window's maximum always at the front. |
| Difficulty | Advanced |
| Tags | Arrays, Sliding Window, Deque |
| Interview Focus | Recognizing that once a larger value enters the window, every smaller value still sitting ahead of it can be discarded immediately, since it can never again be the maximum. |

---

## 3. Understand the Problem

Given an array **nums** and a window size **k**, a window of size k slides from the very left of the array to the very right, one position at a time. Return the maximum value inside the window at every position it stops at.

> **Analogy: A Spotlight Sweeping Across a Stage**
> 
> Like a spotlight of fixed width sweeping across a stage full of performers of different heights, and at every position the spotlight stops at, announcing the tallest performer currently standing inside its beam.

![](../images/sliding-window-maximum/1784664657326-184875461.png)

*Report the maximum value inside a fixed size window as it slides across the array*

---

## 4. Understand with Examples

### Example: nums = [1, 3, -1, -3, 5, 3, 6, 7], k = 3

| Window | Values | Maximum |
|---|---|---|
| positions 0 to 2 | [1, 3, -1] | 3 |
| positions 1 to 3 | [3, -1, -3] | 3 |
| positions 2 to 4 | [-1, -3, 5] | 5 |
| positions 4 to 6 | [5, 3, 6] | 6 |
| positions 5 to 7 | [3, 6, 7] | 7 |

### Example: nums = [1], k = 1

| Window | Values | Maximum |
|---|---|---|
| the only position | [1] | 1 |

### Edge case: k equals the array length

When the window is exactly as wide as the whole array, there is only one window position, and its maximum is simply the largest value in the **entire array**.

---

## 5. How Should We Think?

It helps to ask why a single running maximum, the trick that worked so well before, is not enough on its own here.

> 💡 **How Should We Think?**
> 
> Observation 1: Best Time to Buy and Sell Stock tracked one running value that only ever needed to grow, but here the window has a leading edge that can slide past the position holding the current maximum, and a plain running value has no way to "forget" a value that has expired.  
>   
> Observation 2: Maximum Product Subarray already showed that some problems need more than one tracked value at once, tracking a running minimum alongside a running maximum, since either could matter later.  
>   
> Observation 3: Here, the key realization is different: once a larger value enters the window, every smaller value still sitting ahead of it in the window can never again be the maximum for any future window, since the new, larger value will always outlast it in every window that still contains both.  
>   
> Observation 4: Maintaining a deque of indices whose values are kept strictly decreasing from front to back, discarding smaller trailing values the moment a larger one arrives, and dropping the front once its index slides out of the window, keeps the front always equal to the current window's true maximum, confirmed by tracing nums equal to [1, 3, -1, -3, 5] with k equal to 3 through to the correct maxima, 3, 3, 5.

Recognizing that an expired smaller value can be discarded the instant a larger value arrives, not just when it eventually slides out of the window, is what turns rescanning every window into a single pass with a monotonic deque.

---

## 6. Brute Force Solution

For every window position, scan all k elements inside that window directly to find the maximum.

### Step by step algorithm

- For every starting position of the window, look at all k elements it currently covers.
- Find the maximum among those k elements directly.
- Record that maximum before sliding the window one position to the right.

**python**

```python
def max_sliding_window(nums, k):
    n = len(nums)
    result = []
    for i in range(n - k + 1):                              # every possible window start
        window_max = max(nums[i:i + k])                        # scan all k elements in this window
        result.append(window_max)
    return result


if __name__ == "__main__":
    nums = [1, 3, -1, -3, 5, 3, 6, 7]
    k = 3
    print(max_sliding_window(nums, k))
```

**java**

```java
import java.util.*;

public class Main {
    int[] maxSlidingWindow(int[] nums, int k) {
        int n = nums.length;
        int[] result = new int[n - k + 1];
        for (int i = 0; i <= n - k; i++) {                        // every possible window start
            int windowMax = Integer.MIN_VALUE;
            for (int j = i; j < i + k; j++) {                        // scan all k elements in this window
                windowMax = Math.max(windowMax, nums[j]);
            }
            result[i] = windowMax;
        }
        return result;
    }

    public static void main(String[] args) {
        int[] nums = {1, 3, -1, -3, 5, 3, 6, 7};
        int k = 3;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maxSlidingWindow(nums, k)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maxSlidingWindow(vector<int>& nums, int k) {
    int n = (int)nums.size();
    vector<int> result;
    for (int i = 0; i <= n - k; i++) {                         // every possible window start
        int windowMax = INT_MIN;
        for (int j = i; j < i + k; j++) {                         // scan all k elements in this window
            windowMax = max(windowMax, nums[j]);
        }
        result.push_back(windowMax);
    }
    return result;
}

int main() {
    vector<int> nums = {1, 3, -1, -3, 5, 3, 6, 7};
    int k = 3;
    vector<int> result = maxSlidingWindow(nums, k);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every window position independently scans its own k elements, so no information about the maximum is carried over from the previous window position.
- The loop runs for every valid starting position, from 0 up to n minus k inclusive, producing exactly one output value per window.
- This directly matches the problem statement, but discards nearly all of the useful information the previous window already computed.

---

## 7. Analyze the Brute Force

Every window is scanned directly for its true maximum, so the result is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n times k), rescanning k elements at every one of the roughly n window positions.  
> **Space:** O(1) extra, not counting the output.

**Limitation:** consecutive windows overlap in all but two elements, yet the maximum is recomputed completely from scratch every single time, throwing away almost all of the useful information from the previous window.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it treats every window as brand new, ignoring that consecutive windows share all but two of their k elements.  
>   
> Why a single running maximum is not enough here: the window's leading edge can slide past the position holding the current maximum, and a plain running value cannot "forget" that it has expired.  
>   
> What actually can be discarded safely: once a larger value enters from the right, every smaller value still sitting ahead of it can never again be the maximum for any future window, since the new value will always outlast it while both remain in view.  
>   
> The core idea: maintain a deque of indices with strictly decreasing values from front to back, discarding smaller trailing values immediately and dropping an expired front index, so the front is always the current window's maximum.

Keep a deque (double ended queue) of indices, maintained so that the values it points to are always in decreasing order from front to back. Before adding a new index, remove indices from the back whose values are smaller than the new value, since those values can never again be the maximum while this new, larger value remains in the window. Also remove the index at the front if it has slid out of the current window. The front of the deque is then always the index of the current window's maximum.

---

## 9. Optimized Solution

Maintain a monotonic decreasing deque of indices as the window slides.

### Dry run for nums = [1, 3, -1, -3, 5], k = 3

| Index processed | Value | Deque after processing (indices) | Window max once size k reached |
|---|---|---|---|
| 0 | 1 | [0] | window not full yet |
| 1 | 3 | [1] (0 popped, 1 is bigger) | window not full yet |
| 2 | -1 | [1, 2] | window [0,1,2]: max is nums[1] = 3 |
| 3 | -3 | [1, 2, 3] | window [1,2,3]: max is nums[1] = 3 |
| 4 | 5 | [4] (1, 2, 3 all popped, 5 is bigger) | window [2,3,4]: max is nums[4] = 5 |

![](../images/sliding-window-maximum/1784664659339-462241649.png)

*Optimized: a monotonic decreasing deque keeps the current maximum always at the front*

**python**

```python
from collections import deque

def max_sliding_window(nums, k):
    dq = deque()                                            # stores indices, values decreasing front to back
    result = []
    for i, num in enumerate(nums):
        while dq and nums[dq[-1]] < num:
            dq.pop()                                              # smaller values can never be the max again
        dq.append(i)
        if dq[0] <= i - k:
            dq.popleft()                                           # this index has slid out of the window
        if i >= k - 1:
            result.append(nums[dq[0]])                              # front of the deque is the current max
    return result


if __name__ == "__main__":
    nums = [1, 3, -1, -3, 5, 3, 6, 7]
    k = 3
    print(max_sliding_window(nums, k))
```

**java**

```java
import java.util.*;

public class Main {
    int[] maxSlidingWindow(int[] nums, int k) {
        Deque<Integer> dq = new ArrayDeque<>();                    // stores indices, values decreasing front to back
        int n = nums.length;
        int[] result = new int[n - k + 1];
        for (int i = 0; i < n; i++) {
            while (!dq.isEmpty() && nums[dq.peekLast()] < nums[i]) {
                dq.pollLast();                                          // smaller values can never be the max again
            }
            dq.addLast(i);
            if (dq.peekFirst() <= i - k) {
                dq.pollFirst();                                          // this index has slid out of the window
            }
            if (i >= k - 1) {
                result[i - k + 1] = nums[dq.peekFirst()];                  // front of the deque is the current max
            }
        }
        return result;
    }

    public static void main(String[] args) {
        int[] nums = {1, 3, -1, -3, 5, 3, 6, 7};
        int k = 3;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maxSlidingWindow(nums, k)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maxSlidingWindow(vector<int>& nums, int k) {
    deque<int> dq;                                              // stores indices, values decreasing front to back
    int n = (int)nums.size();
    vector<int> result;
    for (int i = 0; i < n; i++) {
        while (!dq.empty() && nums[dq.back()] < nums[i]) {
            dq.pop_back();                                            // smaller values can never be the max again
        }
        dq.push_back(i);
        if (dq.front() <= i - k) {
            dq.pop_front();                                            // this index has slid out of the window
        }
        if (i >= k - 1) {
            result.push_back(nums[dq.front()]);                         // front of the deque is the current max
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 3, -1, -3, 5, 3, 6, 7};
    int k = 3;
    vector<int> result = maxSlidingWindow(nums, k);
    for (int val : result) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because the deque only ever keeps indices whose values could still possibly become a future window's maximum, in strictly decreasing order, so the front index always points to the largest value that has neither been beaten by a later, larger value nor slid outside the current window.

| Case | What Happens | Result |
|---|---|---|
| A new value is larger than values at the back of the deque | Those smaller trailing indices are popped before the new index is added | The deque never holds a value that can no longer possibly be a future maximum |
| The index at the front has fallen outside the current window | It is popped from the front before reading the maximum | The reported maximum always belongs to a value still inside the current window |

> **Time and Space Complexity**
> 
> **Time:** O(n), each index is pushed and popped from the deque at most once overall.  
> **Space:** O(k), the deque never holds more indices than the window size.

---

## 10. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan every window) | O(n times k) | O(1) extra | No, every window is scanned independently | Correct, but far too slow whenever k is large. |
| Optimized (monotonic decreasing deque) | O(n) | O(k) | Yes, expired values are discarded, not rescanned | The expected answer, the standard sliding window maximum pattern. |

---

## 11. Key Takeaways

The monotonic deque is the standard technique whenever a window needs to answer "what is the current max (or min)" as it slides, since it discards values that can never possibly matter again the moment a larger value arrives.

### Common Mistakes

- Popping from the back based on index instead of value, which is backwards. It is the value comparison that determines whether an old index can be discarded.
- Forgetting to check whether the front index has slid out of the window before reading it as the current maximum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to 1 | Every element is its own window and the answer is simply the array itself. |
| k equal to the array length | There is only a single window covering everything. |

### Interview Tips

Emphasize why the deque stores indices rather than values directly: the index is what is needed to detect when an old maximum has slid out of the current window.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid rescanning every window"**, think: a monotonic decreasing deque of indices, discarding values that can never be the max again.  
> If the interviewer says **"why store indices instead of values"**, think: an index is needed to detect when the current maximum has slid outside the window.  
> If the interviewer says **"what if you needed the minimum instead"**, think: the exact same deque idea, but kept strictly increasing from front to back instead of decreasing.

### Interview Follow-up Questions

- Why can a smaller value be safely discarded the moment a larger value enters the window, even before it would naturally slide out?
- How would this approach change if the window needed to track the minimum instead of the maximum?
- Why does each index get pushed and popped from the deque at most once, giving an overall O(n) time complexity?
- How would you adapt this to report both the maximum and minimum for every window simultaneously?
- How would the approach change if the window size itself could vary from one position to the next?

### Pattern Connections

- Best Time to Buy and Sell Stock, whose single running value is the simpler ancestor of tracking a value that can expire here.
- Maximum Product Subarray, whose paired running max and min already showed that some sliding problems need more than one tracked value at once.
- Any "maximum or minimum over every window of fixed size" problem, where a monotonic deque is the standard technique to avoid rescanning each window from scratch.

> **Complexity Summary**
> 
> Brute force: O(n times k) time, O(1) extra space. Optimized: O(n) time, O(k) space, using a monotonic deque.

---

## 12. Final Summary

- **Pattern:** a monotonic decreasing deque of indices, keeping the current window's maximum always at the front.
- **Core Idea:** once a larger value enters the window, every smaller value still ahead of it can be discarded immediately, since it can never again be a future window's maximum, letting a single pass replace rescanning every window.
- **Time:** O(n times k) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) extra for the brute force, O(k) for the optimized approach's deque.
- **Most Important Observation:** a value can be discarded the moment it is proven irrelevant, not only once it physically slides out of the window.
- **Interview Difficulty:** the brute force is trivial; correctly maintaining the monotonic deque invariant, and explaining why it is correct, is what shows real depth.
- **One line memory trick:** keep the deque strictly decreasing, drop smaller values on arrival, drop expired values on exit.

---

# Practice in the code editor

## Problem

You are given an array of integers nums, there is a sliding window of size k which is moving from the very left of the array to the very right. You can only see the k numbers in the window. Each time the sliding window moves right by one position.

Return the max sliding window.

The first window covers nums[0..k-1], the next covers nums[1..k], and so on until the window covers the last k elements, so there are exactly n - k + 1 windows and the answer has one value per window, in order. The maximum of a window is its largest value; duplicates and negative numbers are allowed. When k == 1 the answer is the array itself, and when k == n there is a single window.

Input format: The first line contains two integers n and k separated by a space, where n is the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the n - k + 1 window maximums on one line, in order, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,3,-1,-3,5,3,6,7], k = 3
Output: [3,3,5,5,6,7]
```

The windows are [1,3,-1] with max 3, [3,-1,-3] with max 3, [-1,-3,5] with max 5, [-3,5,3] with max 5, [5,3,6] with max 6 and [3,6,7] with max 7.
**Example 2**

```
Input:  nums = [1], k = 1
Output: [1]
```

There is one window, [1], whose maximum is 1.
**Example 3**

```
Input:  nums = [9,8,7,6], k = 2
Output: [9,8,7]
```

The windows are [9,8], [8,7] and [7,6], with maximums 9, 8 and 7.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`
- `1 <= k <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Recomputing the maximum of every window from scratch works but repeats a lot of comparisons across overlapping windows.

</details>

<details><summary>Hint 2</summary>

Maintain a deque of indices where the corresponding values are in decreasing order; the front of the deque is always the maximum of the current window.

</details>

<details><summary>Hint 3</summary>

Before adding a new index, remove any indices from the back whose values are smaller than the new one, since they can never be the maximum again while the new, larger value is still in the window. Also remove the front index once it slides out of the current window's range.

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
    // Print the maximum of each contiguous window of size k, space-separated.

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
        // Print the maximum of each contiguous window of size k, space-separated.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum of each contiguous window of size k, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum of each contiguous window of size k, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
8 3
1 3 -1 -3 5 3 6 7
```

Expected output:

```
3 3 5 5 6 7
```
**Test 2**

Input:

```
1 1
1
```

Expected output:

```
1
```

