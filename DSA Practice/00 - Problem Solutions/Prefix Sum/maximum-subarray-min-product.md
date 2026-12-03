# Maximum Subarray Min-Product

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: prefix-sum, monotonic-stack · Category: Prefix Sum

> Brute force to optimized: tracking min and sum incrementally for every starting index versus a monotonic stack for each index's widest span as the minimum, combined with prefix sums.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-subarray-min-product  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-subarray-min-product

## 1. Problem Statement

**Problem Summary:** The min-product of an array is the minimum value in the array, multiplied by the sum of the array. Given an integer array nums (all values positive), find the maximum min-product of any non-empty contiguous subarray of nums. Return the answer modulo 1,000,000,007.

![](../images/maximum-subarray-min-product/1785401052223-420228238.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of positive integers |
| Output | The maximum value of min(subarray) times sum(subarray), modulo 1,000,000,007 |
| Goal | Find this without checking every subarray's min and sum from scratch |
| Constraints | 1 <= nums.length <= 100000; 1 <= nums[i] <= 1000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The answer depends on the MINIMUM of a subarray | For each index, find the widest subarray where that index's value is still the minimum, using a monotonic stack |
| Once the widest valid span for a minimum is known, its sum is needed quickly | Prefix sums, to get any span's sum in O(1) |

---

## 3. Understand the Problem

For every possible non-empty contiguous subarray, multiply its minimum element by its total sum. Find the largest such product across all subarrays.

> **Analogy: Finding the Best Trade-off Between a Weak Link and Total Volume**
> 
> Picture a subarray as a chain, its "strength" being its weakest link (the minimum), multiplied by its total "volume" (the sum). A longer chain has more volume, but adding more links can only lower or maintain the weakest link, so the best chain balances length against not diluting its weakest link too much.

![](../images/maximum-subarray-min-product/1785401053926-973664462.png)

*For each index, its widest span where it remains the minimum, bounded by nearer smaller elements*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 2]

The subarray [2,3,2] has minimum 2 and sum 7, giving a min-product of 14, the best possible.

### Example: nums = [2, 3, 3, 1, 2]

The subarray [3,3] has minimum 3 and sum 6, giving a min-product of 18.

### Example: nums = [3, 1, 5, 6, 4, 2]

The subarray [5,6,4] has minimum 4 and sum 15, giving a min-product of 60.

---

## 5. How Should We Think?

Before checking every subarray's minimum and sum directly, notice that for any fixed index treated as "the minimum," there is a well-defined widest subarray where it actually remains the minimum.

> 💡 **Building the Intuition**
> 
> Observation 1: For index i to be the minimum of a subarray, that subarray cannot extend past the nearest element to the left, or to the right, that is smaller than nums[i].  
>   
> Observation 2: The widest possible subarray where nums[i] is the minimum spans exactly from just after its nearest smaller element on the left, to just before its nearest smaller element on the right.  
>   
> Observation 3: Since a larger sum only helps the min-product (values are positive), the best candidate for index i as the minimum is always this single widest span, no other width for this same minimum needs checking.  
>   
> Observation 4: The nearest smaller element to the left and right, for every index, can be found in O(n) total using a monotonic increasing stack, and the span's sum can be found in O(1) with a prefix sum array.

This leads directly to: for every index, use a monotonic stack to find its nearest smaller neighbors on both sides, then use prefix sums to get that widest span's sum in O(1), and take the best min-product across all indices.

---

## 6. Brute Force Solution

For every possible subarray, track its minimum and its sum directly as it grows, and compute the min-product at each step.

### Step by step algorithm

- For every starting index i, extend an ending index j from i onward.
- Maintain the running minimum and running sum of nums[i..j] incrementally.
- At each j, compute the running minimum times the running sum, and track the best value seen.

![](../images/maximum-subarray-min-product/1785401055425-532475722.png)

*Brute force flow: track min and sum incrementally for every starting index*

**python**

```python
def max_sum_min_product(nums):
    MOD = 1_000_000_007
    n = len(nums)
    best = 0
    for i in range(n):
        cur_min, cur_sum = nums[i], 0
        for j in range(i, n):
            cur_min = min(cur_min, nums[j])       # widen the subarray, recheck the minimum
            cur_sum += nums[j]
            best = max(best, cur_min * cur_sum)
    return best % MOD
```

**java**

```java
public class Main {
    static long maxSumMinProduct(int[] nums) {
        long MOD = 1_000_000_007L;
        int n = nums.length;
        long best = 0;
        for (int i = 0; i < n; i++) {
            long curMin = nums[i], curSum = 0;
            for (int j = i; j < n; j++) {
                curMin = Math.min(curMin, nums[j]);    // widen the subarray, recheck the minimum
                curSum += nums[j];
                best = Math.max(best, curMin * curSum);
            }
        }
        return best % MOD;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long maxSumMinProduct(vector<int>& nums) {
    const long long MOD = 1000000007;
    int n = nums.size();
    long long best = 0;
    for (int i = 0; i < n; i++) {
        long long curMin = nums[i], curSum = 0;
        for (int j = i; j < n; j++) {
            curMin = min(curMin, (long long)nums[j]);    // widen the subarray, recheck the minimum
            curSum += nums[j];
            best = max(best, curMin * curSum);
        }
    }
    return best % MOD;
}
```

### Why the code is written this way

- The running minimum and running sum are both updated incrementally as j grows, avoiding a full rescan of the subarray at each step.
- Every starting index i is still tried independently, giving O(n squared) total pairs even though each individual update is O(1).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of start and end indices is examined, even with O(1) incremental updates per step.  
> **Space:** O(1).

**Limitation:** for a fixed starting index, extending further right can only ever lower or maintain the running minimum, meaning most of these n squared candidates are dominated by a single best choice per minimum value, one that can be found directly instead of through this exhaustive scan.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning every start and end pair is wasteful: for a specific value acting as the minimum, the best possible subarray using it is always its single WIDEST valid span, since sum only grows as the span widens and the minimum cannot improve.  
>   
> What defines that widest valid span for index i: it extends exactly from just after the nearest smaller element to the left, to just before the nearest smaller element to the right, since going further in either direction would include a smaller value, changing the minimum.  
>   
> How to find those nearest smaller neighbors efficiently: a monotonic increasing stack processed left to right (for nearest smaller to the left) and right to left (for nearest smaller to the right), each in O(n) total.  
>   
> How to get that span's sum quickly: a prefix sum array, giving any range's sum in O(1).  
>   
> The core idea: for every index, find its widest span as the minimum using two monotonic stack passes, look up that span's sum with prefix sums, and take the best min-product across all indices.

Build a prefix sum array. Using a monotonic increasing stack, find the nearest strictly smaller element to the left and to the right of every index. For each index, its widest valid span as the minimum runs from just after its left neighbor to just before its right neighbor; look up that span's sum in O(1) and multiply by nums[i], tracking the best result.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3, 2]

| Index i (value) | Nearest smaller left | Nearest smaller right | Widest span | Min-product |
|---|---|---|---|---|
| 0 (1) | none | none | [1,2,3,2] | 1 times 8 = 8 |
| 1 (2) | index 0 (value 1) | none | [2,3,2] | 2 times 7 = 14 |
| 2 (3) | index 1 (value 2) | index 3 (value 2) | [3] | 3 times 3 = 9 |
| 3 (2) | index 0 (value 1) | none | [2,3,2] | 2 times 7 = 14 |

![](../images/maximum-subarray-min-product/1785401056899-47249256.png)

*Optimized flow: monotonic stack for the widest span, prefix sums for its total*

**python**

```python
def max_sum_min_product(nums):
    MOD = 1_000_000_007
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    left_smaller = [-1] * n
    stack = []
    for i in range(n):
        while stack and nums[stack[-1]] >= nums[i]:
            stack.pop()
        left_smaller[i] = stack[-1] if stack else -1        # nearest strictly smaller, to the left
        stack.append(i)

    right_smaller = [n] * n
    stack = []
    for i in range(n - 1, -1, -1):
        while stack and nums[stack[-1]] >= nums[i]:
            stack.pop()
        right_smaller[i] = stack[-1] if stack else n         # nearest strictly smaller, to the right
        stack.append(i)

    best = 0
    for i in range(n):
        span_sum = prefix[right_smaller[i]] - prefix[left_smaller[i] + 1]  # widest span's sum, O(1)
        best = max(best, nums[i] * span_sum)
    return best % MOD
```

**java**

```java
import java.util.*;

public class Main {
    static long maxSumMinProduct(int[] nums) {
        long MOD = 1_000_000_007L;
        int n = nums.length;
        long[] prefix = new long[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

        int[] leftSmaller = new int[n];
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            while (!stack.isEmpty() && nums[stack.peek()] >= nums[i]) stack.pop();
            leftSmaller[i] = stack.isEmpty() ? -1 : stack.peek();     // nearest strictly smaller, to the left
            stack.push(i);
        }
        int[] rightSmaller = new int[n];
        stack.clear();
        for (int i = n - 1; i >= 0; i--) {
            while (!stack.isEmpty() && nums[stack.peek()] >= nums[i]) stack.pop();
            rightSmaller[i] = stack.isEmpty() ? n : stack.peek();     // nearest strictly smaller, to the right
            stack.push(i);
        }
        long best = 0;
        for (int i = 0; i < n; i++) {
            long spanSum = prefix[rightSmaller[i]] - prefix[leftSmaller[i] + 1];  // O(1) span sum
            best = Math.max(best, nums[i] * spanSum);
        }
        return best % MOD;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long maxSumMinProduct(vector<int>& nums) {
    const long long MOD = 1000000007;
    int n = nums.size();
    vector<long long> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

    vector<int> leftSmaller(n, -1), rightSmaller(n, n);
    vector<int> stack;
    for (int i = 0; i < n; i++) {
        while (!stack.empty() && nums[stack.back()] >= nums[i]) stack.pop_back();
        leftSmaller[i] = stack.empty() ? -1 : stack.back();      // nearest strictly smaller, to the left
        stack.push_back(i);
    }
    stack.clear();
    for (int i = n - 1; i >= 0; i--) {
        while (!stack.empty() && nums[stack.back()] >= nums[i]) stack.pop_back();
        rightSmaller[i] = stack.empty() ? n : stack.back();      // nearest strictly smaller, to the right
        stack.push_back(i);
    }
    long long best = 0;
    for (int i = 0; i < n; i++) {
        long long spanSum = prefix[rightSmaller[i]] - prefix[leftSmaller[i] + 1];  // O(1) span sum
        best = max(best, (long long)nums[i] * spanSum);
    }
    return best % MOD;
}
```

### Why This Works

For any index used as the minimum, the widest span in which it remains the minimum is bounded exactly by its nearest strictly smaller neighbors, going any further would introduce a smaller value. Since every value is positive, a wider span always has a larger or equal sum, so this single widest span is always at least as good as any narrower one using the same minimum, making it the only candidate that needs checking per index.

> **Time and Space Complexity**
> 
> **Time:** O(n), two monotonic stack passes plus one pass to compute the answer, each index pushed and popped at most once per pass.  
> **Space:** O(n) for the prefix sums, the stacks, and the nearest-smaller arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (incremental min and sum per start index) | O(n squared) | O(1) | Correct, but re-derives many dominated candidates. |
| Optimized (monotonic stack plus prefix sums) | O(n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

The key insight is that for any value acting as a subarray's minimum, only its single widest valid span ever needs to be checked, since extending as far as possible without introducing a smaller value always maximizes the sum for that minimum. This turns an O(n squared) search into an O(n) one using the classic monotonic-stack "nearest smaller element" technique paired with prefix sums.

### Common Mistakes

- Checking multiple widths for the same minimum value instead of realizing only the single widest span ever matters.
- Using a non-strict comparison in the monotonic stack, which can cause equal values to be double-counted or spans to be computed incorrectly.
- Forgetting to apply the modulo only at the very end, after computing the true (potentially very large) product.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-element array | The min-product is simply that element squared. |
| All elements equal | The whole array is the best subarray, its minimum times its full sum. |

### Interview Tips

Explaining why extending a subarray past the nearest smaller neighbor can only hurt (introducing a smaller minimum) while never being required to help (sum was already maximized within the valid range) is the key justification for why only one span per index needs checking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you avoid checking every possible width for each minimum"**, think: only the widest span before a smaller element interrupts it ever needs to be considered.  
> If the interviewer says **"how do you find that widest span efficiently"**, think: a monotonic increasing stack, run once left to right and once right to left.

### Interview Follow-up Questions

- How would this problem change if nums could contain negative numbers?
- Can you compute the same widest-span information using a single stack pass instead of two separate ones?
- How does this monotonic-stack technique relate to the Largest Rectangle in Histogram problem?

### Pattern Connections

- The monotonic stack "nearest smaller element" technique, also used in Largest Rectangle in Histogram and similar span-based problems.
- Prefix sums, used here purely to make each candidate span's sum an O(1) lookup.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time and O(1) space. The optimized monotonic-stack-plus-prefix-sum approach runs in O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** monotonic stack for nearest-smaller-element spans, combined with prefix sums for O(1) range sums.
- **Core Idea:** for each index as the minimum, only its single widest valid span (bounded by nearer smaller elements) ever needs to be checked.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** since all values are positive, the widest span for a given minimum always has the largest possible sum for that minimum, so no narrower span needs checking.
- **Interview Difficulty:** requires recognizing the monotonic-stack span technique; a common and reusable idea once seen.
- **One line memory trick:** for each index, find its widest span as the minimum with a monotonic stack, then multiply by that span's prefix sum.

---

# Practice in the code editor

## Problem

The min-product of an array is equal to the minimum value in the array multiplied by the array's sum.

For example, the array [3,2,5] (minimum value is 2) has a min-product of 2 * (3+2+5) = 2 * 10 = 20.

Given an array of integers nums, return the maximum min-product of any non-empty subarray of nums. Since the answer may be large, return it modulo 10^9 + 7.

Note that the min-product should be maximized before performing the modulo operation. Testcases are generated such that the maximum min-product without modulo will fit in a 64-bit signed integer.

A subarray is a contiguous part of an array.

Input format: the first line contains an integer n, the length of nums. The second line contains the n positive integers of nums separated by spaces.

Output format: print a single integer, the maximum min-product over all non-empty subarrays, taken modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,2]
Output: 14
```

The maximum min-product is achieved with the subarray [2,3,2] (minimum value is 2). 2 * (2+3+2) = 2 * 7 = 14.
**Example 2**

```
Input:  nums = [2,3,3,1,2]
Output: 18
```

The maximum min-product is achieved with the subarray [3,3] (minimum value is 3). 3 * (3+3) = 3 * 6 = 18.
**Example 3**

```
Input:  nums = [3,1,5,6,4,2]
Output: 60
```

The maximum min-product is achieved with the subarray [5,6,4] (minimum value is 4). 4 * (5+6+4) = 4 * 15 = 60.

## Constraints

- `1 <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^7`

## Hints

<details><summary>Hint 1</summary>

For each index, find the widest subarray where it remains the minimum, using the nearest strictly smaller elements on each side.

</details>

<details><summary>Hint 2</summary>

A monotonic increasing stack finds the nearest smaller element to the left and to the right for every index in linear time.

</details>

<details><summary>Hint 3</summary>

Use prefix sums to compute each candidate span's sum in O(1).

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
    // Print the maximum min-product, modulo 1000000007.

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
        // Print the maximum min-product, modulo 1000000007.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum min-product, modulo 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum min-product, modulo 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 2
```

Expected output:

```
14
```
**Test 2**

Input:

```
5
2 3 3 1 2
```

Expected output:

```
18
```

