# Approximating a Constant Range

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers, sliding-window, monotonic-deque · Category: Two Pointers And Prefix Sum

> Find the longest contiguous range of sensor readings whose maximum and minimum differ by at most 1, using a sliding window maintained with 2 monotonic deques.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1282b-approximating-a-constant-range  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1282b-approximating-a-constant-range

## Problem Statement

Given a sequence of n sensor readings, where every pair of consecutive readings differs by at most 1, find the length of the longest contiguous range where the difference between the maximum and minimum values within that range is at most 1. Such a range is called almost constant.

![Among all contiguous ranges of the sequence, find the longest one whose maximum and minimum values differ by at most 1.](../images/cf-1282b-approximating-a-constant-range/1786443982625-70822744.png)

*Among all contiguous ranges of the sequence, find the longest one whose maximum and minimum values differ by at most 1.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest contiguous subarray whose maximum and minimum values differ by at most 1. |
| Input | The number of readings n, followed by the n reading values. |
| Output | The length of the longest almost constant range. |
| Constraints | 2 <= n <= 10^5, 1 <= a_i <= 10^5, consecutive readings differ by at most 1. |
| Requirements | The chosen range must be contiguous, and its maximum minus minimum must not exceed 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sliding window with monotonic deques, recognizing that a window's maximum and minimum can both be tracked efficiently as the window expands and shrinks across the array. |
| Difficulty | Intermediate |
| Tags | Two Pointers, Sliding Window, Monotonic Deque |
| Interview Focus | Combining a 2-pointer sliding window with monotonic deques to maintain both a running maximum and running minimum efficiently as the window moves. |

---

## Understand the Problem

The condition for a range to be almost constant depends only on its maximum and minimum values, so the task reduces to finding the longest contiguous stretch where these 2 values never differ by more than 1. As a candidate window expands to the right, its maximum can only increase or stay the same, and its minimum can only decrease or stay the same, so once the difference exceeds 1, shrinking from the left is the natural way to bring it back within range.

> **A Simple Way to Picture This**
> 
> Picture stretching a window across the readings, growing it whenever the values inside stay close together, and pulling its left edge forward the moment the spread between the largest and smallest value inside grows too wide.

---

## Understand with Examples

### Example: readings [1, 2, 3, 3, 2]

The range covering the last 4 readings, 2, 3, 3, 2, has maximum 3 and minimum 2, a difference of exactly 1, satisfying the condition, and this turns out to be the longest such range, giving an answer of 4.

![A window sliding across the readings grows while its maximum and minimum stay within 1 of each other, and shrinks from the left the moment they do not.](../images/cf-1282b-approximating-a-constant-range/1786443984791-367990705.png)

*A window sliding across the readings grows while its maximum and minimum stay within 1 of each other, and shrinks from the left the moment they do not.*

### Example: readings [5, 4, 5, 5, 6, 7, 8, 8, 8, 7, 6]

The range 7, 8, 8, 8, 7 has maximum 8 and minimum 7, a difference of 1, satisfying the condition across 5 consecutive readings, which is the longest almost constant range in this sequence.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: whether a window qualifies depends only on its maximum and minimum values, both of which change predictably as the window's edges move.  
>   
> Observation 2: expanding the window's right edge can only ever increase the maximum or decrease the minimum, meaning the window's spread never shrinks on its own as it grows.  
>   
> Observation 3: whenever the spread exceeds 1, shrinking from the left is guaranteed to eventually bring it back within range, since removing elements can only shrink the tracked maximum and minimum toward each other.  
>   
> Observation 4: since the left edge only ever moves forward and the right edge only ever moves forward, tracking the window's maximum and minimum efficiently as both edges slide is the key remaining challenge.

![As the window's right edge always moves forward and its left edge only ever catches up, the total work across the whole scan stays proportional to the array size.](../images/cf-1282b-approximating-a-constant-range/1786443986972-551481598.png)

*As the window's right edge always moves forward and its left edge only ever catches up, the total work across the whole scan stays proportional to the array size.*

This turns the problem into a 2-pointer sliding window, paired with an efficient way to track the window's current maximum and minimum.

---

## Brute Force Solution

A brute force approach might check every possible contiguous subarray directly, recomputing its maximum and minimum from scratch each time, and tracking the length of the longest one satisfying the condition.

### Step by step algorithm

- For each possible starting index of a subarray.
- Extend the subarray 1 element at a time, recomputing the running maximum and minimum as it grows.
- Whenever the maximum minus minimum exceeds 1, stop extending this subarray.
- Track the longest subarray length found that satisfies the condition.
- Return the overall longest length found across all starting indices.

![Recomputing the maximum and minimum from scratch for every possible starting index repeats work that a sliding window would avoid.](../images/cf-1282b-approximating-a-constant-range/1786443988940-458178541.png)

*Recomputing the maximum and minimum from scratch for every possible starting index repeats work that a sliding window would avoid.*

**python**

```python
def brute_force(a):
    n = len(a)
    best = 1
    for i in range(n):
        mn = mx = a[i]
        for j in range(i, n):
            mn = min(mn, a[j])
            mx = max(mx, a[j])
            if mx - mn <= 1:
                best = max(best, j - i + 1)
            else:
                break
    return best
```

**java**

```java
static int bruteForce(int[] a) {
    int n = a.length;
    int best = 1;
    for (int i = 0; i < n; i++) {
        int mn = a[i], mx = a[i];
        for (int j = i; j < n; j++) {
            mn = Math.min(mn, a[j]);
            mx = Math.max(mx, a[j]);
            if (mx - mn <= 1) best = Math.max(best, j - i + 1);
            else break;
        }
    }
    return best;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    int n = a.size();
    int best = 1;
    for (int i = 0; i < n; i++) {
        int mn = a[i], mx = a[i];
        for (int j = i; j < n; j++) {
            mn = min(mn, a[j]);
            mx = max(mx, a[j]);
            if (mx - mn <= 1) best = max(best, j - i + 1);
            else break;
        }
    }
    return best;
}
```

### Why the code is written this way

- Every possible starting index is tried directly, matching the problem's requirement of checking every contiguous subarray.
- The running maximum and minimum are updated incrementally within each starting index's inner loop.
- This approach correctly finds the answer, but recomputes overlapping work across many different starting indices.

---

## Analyze the Brute Force

Since every possible starting index triggers its own inner scan, this approach takes time proportional to n squared in the worst case, which becomes far too slow once n reaches up to 10^5, especially since a sliding window can track the same information incrementally without ever restarting from scratch.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, from the nested scan over every starting index.  
> Space: O(1), beyond the input array itself.

This motivates using a single sliding window across the array, paired with an efficient way to maintain the current window's maximum and minimum.

---

## Optimize the Solution

Maintain 2 monotonic deques as a window slides across the array, 1 tracking candidates for the current window's maximum, 1 tracking candidates for the current window's minimum. Expand the window's right edge each step, and shrink its left edge whenever the tracked maximum minus minimum exceeds 1.

![2 monotonic deques let the sliding window's maximum and minimum both be maintained in constant amortized time per step.](../images/cf-1282b-approximating-a-constant-range/1786443990646-167363009.png)

*2 monotonic deques let the sliding window's maximum and minimum both be maintained in constant amortized time per step.*

- Read the sequence of readings.
- Maintain a deque of indices for the current window's maximum, keeping it in decreasing order of value.
- Maintain a deque of indices for the current window's minimum, keeping it in increasing order of value.
- Expand the window's right edge, updating both deques by removing indices no longer useful.
- While the window's maximum minus minimum exceeds 1, advance the left edge, removing outdated indices from both deques.
- Track the longest window length seen throughout the scan.

---

## Optimized Solution

### Dry run for readings [1, 2, 3, 3, 2]

As the right edge reaches index 2, holding value 3, the window 1, 2, 3 has a spread of 2, exceeding 1, so the left edge advances past the 1. The window 2, 3 then has a spread of 1, which is fine. Continuing to expand through the remaining readings, 3 and 2, the window 2, 3, 3, 2 maintains a spread of exactly 1 throughout, giving a final window length of 4, matching the expected answer.

### Why This Works

Since the window's right edge only ever moves forward and adding an element can only increase the tracked maximum or decrease the tracked minimum, the spread never shrinks on its own as the window grows, meaning the left edge only ever needs to move forward too, never backward, to restore the condition. The monotonic deques let both the maximum and minimum be recovered instantly from their front elements, while each individual array index is pushed and popped from each deque at most once across the entire scan, keeping the total work linear.

### Code walkthrough

**python**

```python
from collections import deque

def solve(a):
    n = len(a)
    max_deque = deque()
    min_deque = deque()
    left = 0
    best = 0

    for right in range(n):
        while max_deque and a[max_deque[-1]] <= a[right]:
            max_deque.pop()
        max_deque.append(right)

        while min_deque and a[min_deque[-1]] >= a[right]:
            min_deque.pop()
        min_deque.append(right)

        while a[max_deque[0]] - a[min_deque[0]] > 1:
            left += 1
            if max_deque[0] < left:
                max_deque.popleft()
            if min_deque[0] < left:
                min_deque.popleft()

        best = max(best, right - left + 1)

    return best
```

**java**

```java
static int solve(int[] a) {
    int n = a.length;
    Deque<Integer> maxDeque = new ArrayDeque<>();
    Deque<Integer> minDeque = new ArrayDeque<>();
    int left = 0, best = 0;

    for (int right = 0; right < n; right++) {
        while (!maxDeque.isEmpty() && a[maxDeque.peekLast()] <= a[right]) maxDeque.pollLast();
        maxDeque.addLast(right);

        while (!minDeque.isEmpty() && a[minDeque.peekLast()] >= a[right]) minDeque.pollLast();
        minDeque.addLast(right);

        while (a[maxDeque.peekFirst()] - a[minDeque.peekFirst()] > 1) {
            left++;
            if (maxDeque.peekFirst() < left) maxDeque.pollFirst();
            if (minDeque.peekFirst() < left) minDeque.pollFirst();
        }

        best = Math.max(best, right - left + 1);
    }

    return best;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int n = a.size();
    deque<int> maxDeque, minDeque;
    int left = 0, best = 0;

    for (int right = 0; right < n; right++) {
        while (!maxDeque.empty() && a[maxDeque.back()] <= a[right]) maxDeque.pop_back();
        maxDeque.push_back(right);

        while (!minDeque.empty() && a[minDeque.back()] >= a[right]) minDeque.pop_back();
        minDeque.push_back(right);

        while (a[maxDeque.front()] - a[minDeque.front()] > 1) {
            left++;
            if (maxDeque.front() < left) maxDeque.pop_front();
            if (minDeque.front() < left) minDeque.pop_front();
        }

        best = max(best, right - left + 1);
    }

    return best;
}
```

---

## Further Optimization (If Possible)

Since every index must be pushed into both deques at least once, and the left edge only ever advances, this sliding window approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every reading must be examined at least once as the right edge of the window, so no approach can process fewer than n readings.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subarray directly) | O(n^2) | O(1) beyond input | Too slow for the given constraints, though simple to reason about. |
| Sliding window with monotonic deques | O(n) | O(n), for the 2 deques | The expected and correct approach, tracking the window's spread efficiently. |

---

## Key Takeaways

The core idea is that when a window's validity depends only on its maximum and minimum, and both values move predictably as the window grows, a sliding window paired with monotonic deques can track them both in linear total time.

### Common Mistakes

- Recomputing the window's maximum and minimum from scratch after every shrink, instead of maintaining them incrementally with deques.
- Forgetting to remove outdated indices from the front of a deque once the left edge advances past them.
- Using a strict greater-than or less-than comparison when maintaining the deques, instead of allowing equal values to be popped for correctness.
- Shrinking the window by more than necessary, instead of stopping as soon as the spread condition is satisfied again.

### Edge Cases

| Case | Detail |
|---|---|
| Every reading being exactly equal | Correctly handled, since the entire array itself satisfies the almost constant condition. |
| Readings alternating by exactly 1 the whole way | Correctly handled, since the sliding window naturally tracks the maximum valid stretch. |
| The longest almost constant range occurring at the very end of the array | Correctly handled, since the window continues sliding all the way to the last index. |
| A sequence of only 2 readings | Correctly handled, since the window logic works identically regardless of array length. |

### Interview Tips

This problem rewards recognizing that a sliding window's validity condition, here max minus min at most 1, can often be tracked incrementally rather than recomputed from scratch. Clearly explaining why monotonic deques let both the maximum and minimum be maintained efficiently demonstrates strong sliding window technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the allowed spread were some larger threshold instead of just 1, think about how the exact same sliding window and deque approach would still apply directly.  
>   
> If they say what if you needed the actual range's start and end indices, not just its length, think about tracking them alongside the best length whenever it improves.  
>   
> If they say can you solve this without deques, think about using a balanced multiset or a different data structure to track the window's maximum and minimum instead.

### Interview Follow up Questions

- How would the solution change if the allowed spread between maximum and minimum were some threshold other than 1?
- How would you modify this approach to also report the actual indices of the longest almost constant range?
- What data structure alternatives exist for tracking a sliding window's maximum and minimum besides monotonic deques?
- How would you adapt this approach if readings could arrive one at a time in a streaming fashion?

### Pattern Connections

- Sliding window with monotonic deques, a recurring technique whenever a window's maximum or minimum needs to be tracked efficiently as it slides.
- 2-pointer window shrinking, a widely useful idea whenever a window's validity condition only ever gets worse as it grows, requiring the left edge to catch up.
- Maintaining running extremes incrementally, a common theme whenever recomputing a value from scratch at every step would be wasteful.

> **Complexity Summary**
> 
> The sliding window with monotonic deques approach runs in O(n) time, using O(n) space for the 2 deques.

---

## Final Summary

- Pattern: sliding window combined with monotonic deques tracking both maximum and minimum.
- Core Idea: a window's spread only worsens as it grows, so shrinking from the left always restores validity, while deques track the extremes efficiently.
- Time: O(n), since every index enters and leaves each deque at most once.
- Space: O(n), for the 2 monotonic deques.
- Most Important Observation: the left edge only ever moves forward, keeping the total sliding window work linear across the whole scan.
- Interview Difficulty: intermediate, a strong combination of 2-pointer sliding window with monotonic deque maintenance.
- One line memory trick: slide the window, track max and min with 2 deques, shrink from the left while the spread exceeds 1.

---

# Practice in the code editor

## Problem

You are given a sequence of n data points a_1, a_2, ..., a_n. There are no big jumps between consecutive data points: for each 1 <= i < n, it is guaranteed that |a_{i+1} - a_i| <= 1.

A range [l, r] of data points (1 <= l <= r <= n) is called almost constant if the difference between the largest and the smallest value in that range is at most 1. Formally, let M be the maximum and m the minimum of a_i for l <= i <= r; the range [l, r] is almost constant if M - m <= 1.

Find the length r - l + 1 of the longest almost constant range.

Input format: the first line contains an integer n, the number of data points. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: print a single integer, the length of the longest almost constant range.

## Examples

**Example 1**

```
Input:  a = [1,2,3,3,2]
Output: 4
```

The range [2, 5] contains the values 2, 3, 3, 2, whose maximum 3 and minimum 2 differ by 1, so it is almost constant with length 4. Any longer range would contain both 1 and 3, which differ by 2.
**Example 2**

```
Input:  a = [5,4,5,5,6,7,8,8,8,7,6]
Output: 5
```

The range [6, 10] contains 7, 8, 8, 8, 7, which differ by at most 1, so its length 5 is the answer. No longer range works.

## Constraints

- `2 <= n <= 100000`
- `1 <= a_i <= 100000`
- `|a_{i+1} - a_i| <= 1 for every 1 <= i < n`

## Hints

<details><summary>Hint 1</summary>

The window's validity depends only on its current maximum and minimum values.

</details>

<details><summary>Hint 2</summary>

Use 2 monotonic deques to track the window's maximum and minimum as it slides.

</details>

<details><summary>Hint 3</summary>

Shrink the window from the left whenever the spread exceeds 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 3 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
11
5 4 5 5 6 7 8 8 8 7 6
```

Expected output:

```
5
```

