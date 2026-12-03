# Sum of Subarray Minimums

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: enumerating every subarray directly versus the monotonic stack contribution technique that counts each element's dominance.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-subarray-minimums  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-subarray-minimums

## 1. Problem Statement

Given an array of integers arr, find the sum of min(b) over every (contiguous) subarray b of arr. Since the answer may be very large, return it modulo 10^9 + 7.

![](../images/sum-of-subarray-minimums/1785053164593-525042740.png)

*The monotonic stack contribution technique finds, for each element, exactly how many subarrays it is the minimum of, without ever enumerating those subarrays directly*

| Aspect | Detail |
|---|---|
| Input | An array of integers arr |
| Output | The sum of minimums over every subarray, modulo 10^9 + 7 |
| Goal | Compute this total in a single linear pass, without enumerating every subarray |
| Constraints | 1 <= arr.length <= 3*10^4; 1 <= arr[i] <= 3*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sum of MIN over every subarray" | The classic monotonic stack "contribution technique": for each element, count exactly how many subarrays it is the minimum of |
| Each element's contribution to the total is its value times the COUNT of subarrays it dominates | That count factors into independent left-boundary and right-boundary choices, each found via a monotonic stack pass |

---

## 3. Understand the Problem

Rather than computing every subarray's minimum directly and summing them, the total can be reframed per ELEMENT: how much does each individual value in arr contribute to the grand total, across every subarray where it happens to be the minimum? Summing each element's value times how many such subarrays it is the minimum of gives the same final answer.

> **Analogy: Tallying How Often Each Team Member Is the "Weakest Link"**
> 
> Imagine every possible contiguous GROUP of team members lined up, and wanting to sum up "the weakest member's skill level" across every such group. Instead of forming every group and checking who is weakest each time, it is equivalent (and far more efficient) to ask, for EACH person individually, "in how many groups am I specifically the weakest one?" and sum up their skill level times that count.

![](../images/sum-of-subarray-minimums/1785053166956-426868357.png)

*For each element, its previous strictly-smaller neighbor and next smaller-or-equal neighbor bound exactly which subarrays it is guaranteed to be the minimum of*

---

## 4. Understand with Examples

### Example: arr = [3,1,2,4]

| Subarray | Minimum |
|---|---|
| [3] | 3 |
| [1] | 1 |
| [2] | 2 |
| [4] | 4 |
| [3,1] | 1 |
| [1,2] | 1 |
| [2,4] | 2 |
| [3,1,2] | 1 |
| [1,2,4] | 1 |
| [3,1,2,4] | 1 |

> **Sum**
> 
> 3+1+2+4+1+1+2+1+1+1 = 17, matching the expected answer

---

## 5. How Should We Think?

Before computing every subarray's minimum by directly tracking a running minimum as each subarray extends (O(n^2)), notice the total sum can be reframed per-element: how many subarrays is EACH element the minimum of, computed directly via monotonic stack boundaries.

> 💡 **Building the Intuition**
> 
> Observation 1: For arr[i] to be the minimum of some subarray, that subarray's left edge must fall strictly AFTER the nearest smaller element to the left (otherwise that smaller element would be included, becoming the TRUE minimum instead), and its right edge must fall at or before the nearest value <= arr[i] to the right.  
>   
> Observation 2: The number of valid LEFT edges is (i - prevLess[i]), and the number of valid RIGHT edges is (nextLessOrEqual[i] - i); since these choices are INDEPENDENT, the total number of subarrays where arr[i] is the minimum is their PRODUCT.  
>   
> Observation 3: Both prevLess and nextLessOrEqual are computed via the standard monotonic stack "next smaller element" technique, just tracking BOUNDARY INDICES rather than resolving direct matches.  
>   
> Observation 4: Using STRICT inequality on the left search and NON-STRICT (<=) on the right search is essential to avoid double-counting when duplicate values are present in the array.

This is the monotonic stack "contribution technique": for each element, count exactly how many subarrays it is the minimum of (via independent left and right boundary counts), multiply by its value, and sum across all elements.

---

## 6. Brute Force Solution

Directly enumerate every subarray, tracking the running minimum as it extends, and sum up each subarray's minimum as it is formed.

### Step by step algorithm

- For each starting index i, extend the subarray one element at a time (index j from i to n-1), updating the running minimum.
- Add the current subarray's minimum to a running total at every extension.

**python**

```python
MOD = 10**9 + 7

def sum_subarray_mins(arr):
    n = len(arr)
    total = 0
    for i in range(n):
        min_val = arr[i]
        for j in range(i, n):                                              # extend the subarray one element at a time
            min_val = min(min_val, arr[j])                                 # track the running minimum as the subarray grows
            total = (total + min_val) % MOD
    return total


if __name__ == "__main__":
    print(sum_subarray_mins([3, 1, 2, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int MOD = 1_000_000_007;

    int sumSubarrayMins(int[] arr) {
        int n = arr.length;
        long total = 0;
        for (int i = 0; i < n; i++) {
            int minVal = arr[i];
            for (int j = i; j < n; j++) {                                            // extend the subarray one element at a time
                minVal = Math.min(minVal, arr[j]);                                      // track the running minimum as the subarray grows
                total = (total + minVal) % MOD;
            }
        }
        return (int) total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] arr = {3, 1, 2, 4};
        System.out.println(solution.sumSubarrayMins(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const int MOD = 1e9 + 7;

int sumSubarrayMins(vector<int>& arr) {
    int n = arr.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {
        int minVal = arr[i];
        for (int j = i; j < n; j++) {                                                // extend the subarray one element at a time
            minVal = min(minVal, arr[j]);                                               // track the running minimum as the subarray grows
            total = (total + minVal) % MOD;
        }
    }
    return (int)total;
}

int main() {
    vector<int> arr = {3, 1, 2, 4};
    cout << sumSubarrayMins(arr) << endl;
    return 0;
}
```

### Why the code is written this way

- Extending the subarray one element at a time lets the running minimum be tracked incrementally, avoiding a full rescan for every subarray.
- The modulo is applied at each addition step to keep the running total from growing unboundedly large.

---

## 7. Analyze the Brute Force

Correctly sums every subarray's minimum, since it directly and completely enumerates every possible (start, end) pair.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), enumerating all O(n^2) subarrays.  
> **Space:** O(1) extra.

**Limitation:** O(n^2) does not scale to the problem's constraints (up to 3*10^4 elements); the monotonic stack contribution technique computes the same total in O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force enumerates every subarray explicitly. Instead, for each element, compute how many subarrays it is the MINIMUM of, using two monotonic stack passes: one finding each element's nearest strictly-smaller left neighbor, one finding its nearest smaller-or-equal right neighbor. Multiply the resulting left-choice-count by right-choice-count, multiply by the element's own value, and sum across all elements.

Compute prevLess[i] via a forward monotonic stack pass (popping while the stack's top is >= arr[i]). Compute nextLessEq[i] via a backward monotonic stack pass (popping while arr[i] is strictly less than the stack's top, so ties remain, giving the <= boundary). Each element's contribution is arr[i] * (i - prevLess[i]) * (nextLessEq[i] - i); sum these (mod 10^9+7).

---

## 9. Optimized Solution

Compute each element's "minimum of how many subarrays" count via two monotonic stack passes, then sum its weighted contribution.

### Dry run for arr = [3,1,2,4]

| Index (value) | prevLess (strictly smaller, left) | nextLessEq (<=, right) | left choices | right choices | Contribution |
|---|---|---|---|---|---|
| 0 (3) | -1 | 1 | 0-(-1)=1 | 1-0=1 | 3*1*1=3 |
| 1 (1) | -1 | 4 (none) | 1-(-1)=2 | 4-1=3 | 1*2*3=6 |
| 2 (2) | 1 | 4 (none) | 2-1=1 | 4-2=2 | 2*1*2=4 |
| 3 (4) | 2 | 4 (none) | 3-2=1 | 4-3=1 | 4*1*1=4 |

> **Final answer**
> 
> 3+6+4+4 = 17, matching the expected result.

**python**

```python
MOD = 10**9 + 7

def sum_subarray_mins(arr):
    n = len(arr)
    prev_less = [-1] * n                                                    # nearest index to the left with a STRICTLY smaller value
    next_less_eq = [n] * n                                                  # nearest index to the right with a value <= arr[i]

    stack = []
    for i in range(n):
        while stack and arr[stack[-1]] >= arr[i]:                          # pop everything NOT strictly smaller than arr[i]
            stack.pop()
        prev_less[i] = stack[-1] if stack else -1
        stack.append(i)

    stack = []
    for i in range(n - 1, -1, -1):
        while stack and arr[i] < arr[stack[-1]]:                           # pop everything STRICTLY bigger than arr[i] (ties stay, giving <=)
            stack.pop()
        next_less_eq[i] = stack[-1] if stack else n
        stack.append(i)

    total = 0
    for i in range(n):
        left = i - prev_less[i]                                            # choices for the subarray's LEFT edge
        right = next_less_eq[i] - i                                        # choices for the subarray's RIGHT edge
        total = (total + arr[i] * left * right) % MOD                     # arr[i] is the minimum in exactly left*right subarrays
    return total


if __name__ == "__main__":
    print(sum_subarray_mins([3, 1, 2, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    int MOD = 1_000_000_007;

    int sumSubarrayMins(int[] arr) {
        int n = arr.length;
        int[] prevLess = new int[n];
        int[] nextLessEq = new int[n];
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            while (!stack.isEmpty() && arr[stack.peek()] >= arr[i]) stack.pop();       // pop everything NOT strictly smaller than arr[i]
            prevLess[i] = stack.isEmpty() ? -1 : stack.peek();
            stack.push(i);
        }
        stack.clear();
        for (int i = n - 1; i >= 0; i--) {
            while (!stack.isEmpty() && arr[i] < arr[stack.peek()]) stack.pop();          // pop everything STRICTLY bigger than arr[i] (ties stay, giving <=)
            nextLessEq[i] = stack.isEmpty() ? n : stack.peek();
            stack.push(i);
        }
        long total = 0;
        for (int i = 0; i < n; i++) {
            long left = i - prevLess[i];                                                    // choices for the subarray's LEFT edge
            long right = nextLessEq[i] - i;                                                  // choices for the subarray's RIGHT edge
            total = (total + (long) arr[i] * left * right) % MOD;                            // arr[i] is the minimum in exactly left*right subarrays
        }
        return (int) total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] arr = {3, 1, 2, 4};
        System.out.println(solution.sumSubarrayMins(arr));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const int MOD = 1e9 + 7;

int sumSubarrayMins(vector<int>& arr) {
    int n = arr.size();
    vector<int> prevLess(n), nextLessEq(n);
    vector<int> stack;
    for (int i = 0; i < n; i++) {
        while (!stack.empty() && arr[stack.back()] >= arr[i]) stack.pop_back();          // pop everything NOT strictly smaller than arr[i]
        prevLess[i] = stack.empty() ? -1 : stack.back();
        stack.push_back(i);
    }
    stack.clear();
    for (int i = n - 1; i >= 0; i--) {
        while (!stack.empty() && arr[i] < arr[stack.back()]) stack.pop_back();              // pop everything STRICTLY bigger than arr[i] (ties stay, giving <=)
        nextLessEq[i] = stack.empty() ? n : stack.back();
        stack.push_back(i);
    }
    long long total = 0;
    for (int i = 0; i < n; i++) {
        long long left = i - prevLess[i];                                                      // choices for the subarray's LEFT edge
        long long right = nextLessEq[i] - i;                                                    // choices for the subarray's RIGHT edge
        total = (total + (long long)arr[i] * left * right) % MOD;                               // arr[i] is the minimum in exactly left*right subarrays
    }
    return (int)total;
}

int main() {
    vector<int> arr = {3, 1, 2, 4};
    cout << sumSubarrayMins(arr) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear monotonic stack passes.  
> **Space:** O(n), for the stacks and boundary arrays.

### Why This Works

For arr[i] to be the minimum of a subarray, every element within that subarray must be >= arr[i], and the boundaries of the LARGEST such subarray are exactly determined by where a smaller (or, on one side, smaller-or-equal) value appears. Since the left-edge choice and right-edge choice are entirely independent (any valid left edge can pair with any valid right edge), multiplying their counts gives the exact total number of subarrays where arr[i] is the minimum, directly usable as a multiplier for its contribution.

| Case | What happens |
|---|---|
| prevLess[i] search (forward pass) | Pops while the stack's top is >= arr[i], correctly finding the nearest STRICTLY smaller left neighbor |
| nextLessEq[i] search (backward pass) | Pops while arr[i] is strictly less than the stack's top, correctly finding the nearest smaller-OR-EQUAL right neighbor |
| Duplicate values in the array | The asymmetric (strict vs. non-strict) tie-breaking prevents any subarray from being double-counted across multiple equal-valued "minimum" claims |

### Code walkthrough

- The modulo operation is applied after each addition to the running total, preventing overflow while accumulating potentially many large contributions.
- Using a wider integer type (long/long long) for intermediate products (arr[i] * left * right) avoids overflow before the modulo is applied.
- The two monotonic stack passes are structurally identical to the standard "next smaller element" technique, just repurposed to find BOUNDARY indices rather than resolve direct value matches.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (enumerate every subarray directly) | O(n^2) | O(1) extra | Simple and direct, but does not scale to large inputs |
| Optimized (monotonic stack contribution technique) | O(n) | O(n) | Computes each element's total contribution directly, without enumerating subarrays |

---

## 11. Key Takeaways

"Sum of X over all subarrays," where X is an extreme value (min or max), is the defining signal for the monotonic stack contribution technique: reframe the sum per-ELEMENT (how many subarrays is this element the extreme of?) rather than per-SUBARRAY.

### Common mistakes

- Using the SAME tie-breaking rule on both sides (both strict or both non-strict), which double-counts (or under-counts) subarrays containing duplicate values.
- Forgetting the modulo operation, or applying it inconsistently, risking overflow or an incorrect final answer.
- Confusing this problem with Sum of Subarray Ranges (which needs BOTH sum of minimums AND sum of maximums, subtracted); this problem only needs the minimum half.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | The only subarray's minimum is that element itself, so the answer is just that value |
| All elements equal | Every subarray's minimum is that same value; the contribution technique still correctly sums n*(n+1)/2 copies of it |
| Strictly increasing array | Every subarray's minimum is simply its FIRST element, correctly reflected in each element's boundary counts |

### Interview tips

- Explicitly stating "reframe per-element: how many subarrays is THIS specific value the minimum of?" up front demonstrates the key insight that separates this from a naive enumeration approach.

> **If The Interviewer Says This, Think This**
> 
> "Sum of [min/max] over ALL subarrays" points directly to the monotonic stack contribution technique: count, for each element, how many subarrays it is the extreme of.

### Interview Follow-up Questions

- How does this problem relate to Sum of Subarray Ranges elsewhere in this category? Sum of Subarray Ranges computes exactly this SAME sum of minimums, plus its mirror-image sum of maximums, then subtracts them.
- Why is the asymmetric tie-breaking (strict on one side, non-strict on the other) necessary? Without it, a subarray containing multiple copies of the minimum value could have MULTIPLE elements each independently claiming to be "the minimum," inflating the total count.
- How would you adapt this to find the sum of subarray PRODUCTS of the minimum, rather than just the sum? A similar contribution technique could work, though products (rather than sums) generally require different aggregation strategies, since contributions do not combine additively in the same simple way.

### Pattern Connections

- The foundational half of Sum of Subarray Ranges elsewhere in this category, which combines this exact technique with its mirror-image "sum of subarray maximums."

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic stack contribution technique): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic stack contribution technique
- **Core Idea:** For each element, count exactly how many subarrays it is the minimum of, using previous-strictly-smaller and next-smaller-or-equal boundaries (found via monotonic stacks), then sum each element's value times that count
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Reframing "sum over subarrays" as "sum over elements, weighted by how many subarrays each dominates" avoids ever enumerating subarrays directly
- **Interview Difficulty:** Hard
- **One-line memory trick:** contribution = arr[i] * (i - prevLess[i]) * (nextLessEq[i] - i), summed (mod 10^9+7)

---

# Practice in the code editor

## Problem

Given an array of integers arr, find the sum of min(b), where b ranges over every (contiguous) subarray of arr. Since the answer may be large, return the answer modulo 10^9 + 7.

For every pair of positions i <= j, take the subarray arr[i..j], find its smallest element, and add it to the total. Subarrays at different positions are counted separately even if they contain the same values. An array of length n has n * (n + 1) / 2 subarrays, so checking them one by one is too slow for the largest inputs; a common approach finds, for each element, how many subarrays have it as their minimum using a monotonic stack.

Input format: The first line contains the integer n, the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: Print a single integer, the sum of the minimums of all subarrays modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  arr = [3,1,2,4]
Output: 17
```

Subarrays are [3], [1], [2], [4], [3,1], [1,2], [2,4], [3,1,2], [1,2,4], [3,1,2,4]. Minimums are 3, 1, 2, 4, 1, 1, 2, 1, 1, 1. Sum is 17.
**Example 2**

```
Input:  arr = [11,81,94,43,3]
Output: 444
```

Adding the minimum of each of the 15 subarrays gives 444, which is already smaller than 10^9 + 7.

## Constraints

- `1 <= arr.length <= 3 * 10^4`
- `1 <= arr[i] <= 3 * 10^4`

## Hints

<details><summary>Hint 1</summary>

For each element, count how many subarrays it is the MINIMUM of, rather than enumerating subarrays directly.

</details>

<details><summary>Hint 2</summary>

That count is (i - prevLess[i]) * (nextLessEq[i] - i): the previous strictly-smaller index bounds the left edge, the next smaller-or-equal index bounds the right edge.

</details>

<details><summary>Hint 3</summary>

Compute prevLess and nextLessEq via two monotonic stack passes; sum arr[i] * left * right (mod 10^9+7) across all elements.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Find the sum of min(subarray) over every contiguous subarray of
    // arr, modulo 1e9+7. Use the monotonic stack contribution
    // technique: for each element, count how many subarrays it is the
    // minimum of (via previous-strictly-smaller and next-smaller-or-
    // equal boundaries). Print the total.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Find the sum of min(subarray) over every contiguous subarray of
        // arr, modulo 1e9+7. Use the monotonic stack contribution
        // technique: for each element, count how many subarrays it is the
        // minimum of (via previous-strictly-smaller and next-smaller-or-
        // equal boundaries). Print the total.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Find the sum of min(subarray) over every contiguous subarray of
    # arr, modulo 1e9+7. Use the monotonic stack contribution
    # technique: for each element, count how many subarrays it is the
    # minimum of (via previous-strictly-smaller and next-smaller-or-
    # equal boundaries). Print the total.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Find the sum of min(subarray) over every contiguous subarray of
// arr, modulo 1e9+7. Use the monotonic stack contribution
// technique: for each element, count how many subarrays it is the
// minimum of (via previous-strictly-smaller and next-smaller-or-
// equal boundaries). Print the total.

```

## Sample test cases

**Test 1**

Input:

```
4
3 1 2 4
```

Expected output:

```
17
```
**Test 2**

Input:

```
5
11 81 94 43 3
```

Expected output:

```
444
```

