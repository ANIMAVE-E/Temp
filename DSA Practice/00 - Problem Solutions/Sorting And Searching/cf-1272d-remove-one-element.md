# Remove One Element

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, dynamic-programming, two-pointers · Category: Sorting And Searching

> Maximize the longest strictly increasing contiguous stretch achievable by removing at most 1 array element, using precomputed run lengths combined locally at each removal point.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1272d-remove-one-element  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1272d-remove-one-element

## Problem Statement

Given an array of integers, you may remove at most 1 element from it, leaving either the full array or 1 element fewer. Find the maximum possible length of a strictly increasing contiguous stretch that can be found in the array after this optional removal.

![Removing at most 1 element from the array, then finding the longest strictly increasing contiguous stretch remaining, is exactly what needs to be maximized.](../images/cf-1272d-remove-one-element/1786393491850-774362518.png)

*Removing at most 1 element from the array, then finding the longest strictly increasing contiguous stretch remaining, is exactly what needs to be maximized.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the length of the longest strictly increasing contiguous stretch achievable by removing at most 1 element from the array. |
| Input | The array of integers. |
| Output | The maximum achievable length of a strictly increasing contiguous stretch. |
| Constraints | The array can be large enough that actually removing each element and rescanning from scratch every time is far too slow. |
| Requirements | At most 1 element may be removed, and the resulting stretch must remain contiguous and strictly increasing. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Precomputed run lengths combined at a single removal point, recognizing that removing 1 element can only ever help by joining the increasing stretch immediately before it with the one immediately after it. |
| Difficulty | Advanced |
| Tags | Arrays, Dynamic Programming, Two Pointers |
| Interview Focus | Recognizing that a single point modification's effect is entirely local, letting precomputed information from both sides be combined in constant time per position instead of rescanning the whole array for every possible modification. |

---

## Understand the Problem

Removing 1 interior element from the array only ever affects the strictly increasing stretch right around it, specifically by potentially joining together the stretch that ends just before it and the stretch that begins just after it, and only if the value just before the removed element is smaller than the value just after it. Every other part of the array remains completely unaffected by this single removal.

> **A Simple Way to Picture This**
> 
> Picture the array as a series of increasing staircases separated by drops, removing 1 step can sometimes let 2 neighboring staircases merge into 1 taller staircase, but only if their heights would still line up correctly across the gap.

---

## Understand with Examples

### Example: array 1, 2, 5, 3, 4

Without removing anything, the longest strictly increasing stretch is either 1, 2, 5 or 3, 4, each of length at most 3. Removing the 5 lets the stretch ending at 2 and the stretch starting at 3 connect, since 2 is smaller than 3, giving a combined stretch of 1, 2, 3, 4, with length 4, the best possible outcome.

![Removing the element between 2 stretches lets them connect into 1 longer stretch, exactly when the values on either side of it line up correctly.](../images/cf-1272d-remove-one-element/1786393494022-897249579.png)

*Removing the element between 2 stretches lets them connect into 1 longer stretch, exactly when the values on either side of it line up correctly.*

### Example: when removal does not help

In an array like 5, 1, 2, 4, 3, removing the 4 would try to connect the stretch ending at 2 with the stretch starting at 3, but since 2 is not smaller than 3, this connection fails, and removing that element provides no benefit over simply keeping the array as it is.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: without removing anything, the answer is simply the length of the longest strictly increasing contiguous stretch found directly in the array.  
>   
> Observation 2: removing 1 interior element can only ever help by connecting the stretch ending immediately before it with the stretch starting immediately after it.  
>   
> Observation 3: this connection only succeeds when the value immediately before the removed element is strictly smaller than the value immediately after it.  
>   
> Observation 4: precomputing, for every position, how long the increasing stretch ending there is, and separately how long the increasing stretch starting there is, lets every possible removal be evaluated in constant time.  
>   
> Observation 5: the final answer is the best result found either without removing anything, or across every position where a removal successfully connects its 2 neighboring stretches.

![Precomputing the increasing stretch length ending at every position, and separately starting at every position, lets every possible single removal be evaluated instantly.](../images/cf-1272d-remove-one-element/1786393495882-368224246.png)

*Precomputing the increasing stretch length ending at every position, and separately starting at every position, lets every possible single removal be evaluated instantly.*

This turns the problem into 2 linear precomputation passes, followed by 1 more linear pass combining them.

---

## Brute Force Solution

A brute force approach might actually remove each element 1 at a time, rescanning the resulting array from scratch each time to find its longest strictly increasing contiguous stretch, and tracking the best result found.

### Step by step algorithm

- First, compute the longest strictly increasing stretch in the original array, unmodified.
- For each position in the array, remove that 1 element to form a shorter array.
- Rescan this shorter array from scratch to find its own longest strictly increasing stretch.
- Compare this result against the best found so far, keeping the larger one.
- Report the best result found across every possible removal, including no removal at all.

![Rescanning the entire array from scratch after every single possible removal repeats work that precomputed stretch lengths would avoid entirely.](../images/cf-1272d-remove-one-element/1786393497759-236745127.png)

*Rescanning the entire array from scratch after every single possible removal repeats work that precomputed stretch lengths would avoid entirely.*

**python**

```python
def brute_force(a):
    def longest_increasing(arr):
        if not arr:
            return 0
        best = 1
        current = 1
        for i in range(1, len(arr)):
            if arr[i] > arr[i - 1]:
                current += 1
            else:
                current = 1
            best = max(best, current)
        return best

    n = len(a)
    best = longest_increasing(a)
    for i in range(n):
        without_i = a[:i] + a[i + 1:]
        best = max(best, longest_increasing(without_i))

    return best
```

**java**

```java
static int bruteForce(int[] a) {
    // Rescan the array from scratch after removing each
    // possible position, far too slow once n grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    // Rescan the array from scratch after removing each
    // possible position, far too slow once n grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible removal is tried directly, guaranteeing correctness by exhaustive search.
- Rescanning the shortened array from scratch matches the problem's own definition exactly.
- This approach works correctly on small arrays, but rescanning after every single removal becomes far too slow once the array grows large.

---

## Analyze the Brute Force

Rescanning the entire array from scratch after every possible removal means the total work grows with the square of the array's length, which becomes impractical once the array grows large, especially since a single removal only ever affects a small, local region of the array, never requiring a full rescan to evaluate its effect.

> **Time and Space Complexity**
> 
> Time: O(array length squared), from rescanning after every removal.  
> Space: O(array length), for the shortened array copy.

This motivates precomputing increasing stretch lengths once, then combining them locally for every possible removal.

---

## Optimize the Solution

Precompute, for every position, the length of the strictly increasing stretch ending there, and separately the length of the strictly increasing stretch starting there, using 2 single linear passes. Then, for every interior position, check whether removing it would connect its neighboring stretches, and combine their precomputed lengths if so, tracking the best result throughout.

![Precomputing stretch lengths in 2 linear passes, then combining them locally per position, replaces rescanning the array after every removal.](../images/cf-1272d-remove-one-element/1786393499684-880612748.png)

*Precomputing stretch lengths in 2 linear passes, then combining them locally per position, replaces rescanning the array after every removal.*

- Scan the array once forward, recording at each position how long the increasing stretch ending there currently is.
- Scan the array once backward, recording at each position how long the increasing stretch starting there currently is.
- Start the answer as the largest value found in either of these precomputed stretch lengths.
- For every interior position, check whether the value just before it is smaller than the value just after it, and if so, combine their precomputed stretch lengths and compare against the current best answer.
- Report the best answer found across every position.

---

## Optimized Solution

### Dry run for array 1, 2, 5, 3, 4

The increasing stretch lengths ending at each position are 1, 2, 3, 1, 2, and starting at each position are 1, 1, 1, 2, 1. Checking the interior position holding 5, its neighbors 2 and 3 satisfy 2 is smaller than 3, so combining the ending stretch length at 2, which is 2, with the starting stretch length at 3, which is 2, gives 2 plus 2 equals 4, matching the earlier walkthrough exactly.

### Why This Works

Since removing an interior element only ever has the potential to join the strictly increasing stretch that ends immediately before it with the one that begins immediately after it, and this joining succeeds exactly when the values on either side satisfy the strict increase condition across the gap, precomputing both directions of stretch lengths once and combining them locally at every possible removal point correctly evaluates every removal's true effect without ever needing to rescan the array.

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    inc_end = [1] * n
    for i in range(1, n):
        if a[i] > a[i - 1]:
            inc_end[i] = inc_end[i - 1] + 1

    inc_start = [1] * n
    for i in range(n - 2, -1, -1):
        if a[i] < a[i + 1]:
            inc_start[i] = inc_start[i + 1] + 1

    answer = max(inc_end)
    for i in range(1, n - 1):
        if a[i - 1] < a[i + 1]:
            answer = max(answer, inc_end[i - 1] + inc_start[i + 1])

    return answer
```

**java**

```java
static int solve(int[] a) {
    int n = a.length;
    int[] incEnd = new int[n];
    Arrays.fill(incEnd, 1);
    for (int i = 1; i < n; i++) {
        if (a[i] > a[i - 1]) incEnd[i] = incEnd[i - 1] + 1;
    }

    int[] incStart = new int[n];
    Arrays.fill(incStart, 1);
    for (int i = n - 2; i >= 0; i--) {
        if (a[i] < a[i + 1]) incStart[i] = incStart[i + 1] + 1;
    }

    int answer = 0;
    for (int v : incEnd) answer = Math.max(answer, v);
    for (int i = 1; i < n - 1; i++) {
        if (a[i - 1] < a[i + 1]) {
            answer = Math.max(answer, incEnd[i - 1] + incStart[i + 1]);
        }
    }
    return answer;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int n = a.size();
    vector<int> incEnd(n, 1);
    for (int i = 1; i < n; i++) {
        if (a[i] > a[i - 1]) incEnd[i] = incEnd[i - 1] + 1;
    }

    vector<int> incStart(n, 1);
    for (int i = n - 2; i >= 0; i--) {
        if (a[i] < a[i + 1]) incStart[i] = incStart[i + 1] + 1;
    }

    int answer = *max_element(incEnd.begin(), incEnd.end());
    for (int i = 1; i < n - 1; i++) {
        if (a[i - 1] < a[i + 1]) {
            answer = max(answer, incEnd[i - 1] + incStart[i + 1]);
        }
    }
    return answer;
}
```

---

## Further Optimization (If Possible)

Since both precomputation passes and the final combination pass each take only linear time, and every position is visited a small constant number of times overall, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every position must be examined at least once to determine its local stretch lengths, so no approach can do better than a small constant number of linear passes.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan after every removal) | O(array length squared) | O(array length) | Correct but far too slow once the array grows large. |
| Precomputed stretch lengths, combined locally | O(array length) | O(array length), for the 2 precomputed arrays | The expected and correct approach, exploiting the local nature of a single removal. |

---

## Key Takeaways

The core idea is that a single element removal only ever affects a small, local region of the array, so precomputing stretch information once from both directions lets every possible removal be evaluated instantly, rather than requiring a fresh rescan for each one.

### Common Mistakes

- Forgetting to also consider not removing any element at all, missing cases where the original array already contains the longest stretch.
- Checking whether the removed element's own neighbors satisfy the strict increase condition using the wrong pair of values.
- Only computing 1 direction of stretch lengths, forgetting that both the ending and starting stretch lengths are needed to combine across a removal point.
- Attempting to combine stretches across a removal at the very first or very last position, where no such combination is actually possible.

### Edge Cases

| Case | Detail |
|---|---|
| The entire array already strictly increasing | Correctly results in the full array length as the answer, since no removal is needed. |
| The array strictly decreasing throughout | Correctly results in an answer of 2, since removing any interior element still leaves at most 2 adjacent equal length stretches of 1 unconnected. |
| Only 2 elements in the array | Correctly handled, since removing either 1 leaves a single element, a stretch of length 1, while keeping both may already give a stretch of length 2. |
| Multiple equally long increasing stretches present | Correctly handled, since the maximum comparison naturally selects among them. |

### Interview Tips

This problem rewards recognizing that a single point modification's effect is entirely local, letting precomputed information replace a full rescan for every candidate modification. Clearly explaining why only the immediate neighbors of a removed element matter, and why every other part of the array stays unaffected, demonstrates a strong grasp of localized change analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if up to 2 elements could be removed instead of just 1, think about how the local combination idea would need to consider a small window around each removal rather than a single point.  
>   
> If they say what if the stretch needed to be non-decreasing instead of strictly increasing, think about how the comparison conditions throughout this approach would need to be adjusted.  
>   
> If they say can you also report which element to remove, not just the resulting length, think about how tracking the position achieving the best combination already answers that directly.

### Interview Follow up Questions

- How would this approach change if up to 2 elements could be removed instead of just 1?
- How would you adapt this approach if the stretch needed to be non-decreasing rather than strictly increasing?
- What would change if the array were circular, wrapping from its last element back to its first?
- How would you also report the actual starting and ending indices of the best stretch found?

### Pattern Connections

- Precomputed run lengths from both directions, a recurring technique whenever a single local modification's effect needs to be evaluated efficiently at every position.
- Local change analysis, a widely applicable strategy whenever a small, bounded modification only affects a limited region of a larger structure.
- Dynamic programming over contiguous runs, a foundational pattern across many array based length maximization problems.

> **Complexity Summary**
> 
> The precomputed stretch lengths, combined locally approach runs in O(array length) time, using O(array length) space for the 2 precomputed arrays.

---

## Final Summary

- Pattern: precomputed run lengths from both directions, combined locally at every possible single removal point.
- Core Idea: removing 1 element can only ever help by joining its immediate neighboring increasing stretches, and only when their values line up correctly.
- Time: O(array length), from a small constant number of linear passes.
- Space: O(array length), for the precomputed stretch length arrays.
- Most Important Observation: a single element removal's effect on the array is always entirely local to its immediate neighbors.
- Interview Difficulty: advanced, a rewarding exercise in exploiting the local nature of a bounded modification.
- One line memory trick: precompute stretch lengths ending and starting at every position, then check each gap for a valid connection.

---

# Practice in the code editor

## Problem

You are given an array a consisting of n integers.

You can remove at most one element from this array, so the final length of the array is n - 1 or n.

Your task is to find the maximum possible length of a strictly increasing contiguous subarray of the remaining array.

The contiguous subarray of a with indices from l to r is a[l..r] = a_l, a_{l+1}, ..., a_r. It is called strictly increasing if a_l < a_{l+1} < ... < a_r. Note that equal neighbouring values break a strictly increasing subarray, and a single element on its own is always a strictly increasing subarray of length 1.

Input format: the first line contains an integer n, the number of elements. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: print a single integer, the maximum possible length of a strictly increasing contiguous subarray after removing at most one element.

## Examples

**Example 1**

```
Input:  a = [1,2,5,3,4]
Output: 4
```

Remove the element 5. The array becomes [1,2,3,4], which is strictly increasing over its whole length 4. Without any removal the longest strictly increasing subarray is [1,2,5] of length 3.
**Example 2**

```
Input:  a = [1,1]
Output: 1
```

The two elements are equal, so no strictly increasing subarray has length 2, with or without removing an element. The answer is 1.
**Example 3**

```
Input:  a = [1,2,3,4]
Output: 4
```

The whole array is already strictly increasing, so nothing needs to be removed.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Removing 1 interior element can only ever join the stretch ending right before it with the stretch starting right after it.

</details>

<details><summary>Hint 2</summary>

Precompute, for every position, the increasing stretch length ending there and separately starting there.

</details>

<details><summary>Hint 3</summary>

Combine these precomputed lengths across every interior position where the values on both sides would connect.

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
    for (auto &v : a) cin >> v;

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
1 2 5 3 4
```

Expected output:

```
4
```

