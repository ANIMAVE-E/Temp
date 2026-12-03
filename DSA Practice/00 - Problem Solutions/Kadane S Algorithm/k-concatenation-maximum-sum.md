# K-Concatenation Maximum Sum

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: building and scanning the full repeated array versus Kadane's on 2 copies plus a closed-form adjustment for extra copies.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/k-concatenation-maximum-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/k-concatenation-maximum-sum

## 1. Problem Statement

Given an integer array **arr** and an integer **k**, imagine arr repeated k times to form a much longer array. Return the maximum possible subarray sum of this repeated array, modulo 10^9 + 7. If the best possible sum would be negative, return 0 instead.

![](../images/k-concatenation-maximum-sum/1785011710795-372318898.png)

*Kadane's on just 2 copies of arr, plus extra full copies added only when helpful*

| Aspect | Detail |
|---|---|
| Input | An integer array arr, and an integer k (the number of times arr is conceptually repeated) |
| Output | The maximum subarray sum of arr repeated k times, modulo 10^9 + 7 (or 0 if the best possible sum is negative) |
| Goal | Find this without literally constructing the (potentially enormous) k-times-repeated array |
| Constraints | 1 <= arr.length <= 10^5; 1 <= k <= 10^5; -10^4 <= arr[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array is conceptually repeated k times, which could be astronomically large | Never literally construct the full repeated array; reason about it using only a small, fixed number of copies of arr |
| Any subarray of the repeated array either stays within roughly 2 copies, or benefits from full extra copies in between | Run standard Kadane's Algorithm on just 2 concatenated copies of arr, then separately account for (k-2) additional full copies when they help |
| Extra full copies only ever help if arr's total sum is positive | Adding (k-2) * totalSum to the 2-copy Kadane's result is only valid, and only ever beneficial, when totalSum > 0 |

---

## 3. Understand the Problem

Given arr and k, find the maximum subarray sum achievable in the array formed by repeating arr k times, without physically constructing that (potentially huge) array, returning the result modulo 10^9 + 7 (or 0 if negative).

> **Analogy: Sampling a Repeating Wallpaper Pattern**
> 
> Like having a repeating wallpaper pattern and wanting to know the brightest possible contiguous strip achievable if the pattern repeated k times across a very long wall. Since the pattern repeats identically, any interesting strip either fits within roughly 2 repetitions of the base pattern (capturing any wrap-around effect at a seam) or benefits from including several more FULL repetitions of the pattern in between, but only if a full repetition's own total brightness is positive.

![](../images/k-concatenation-maximum-sum/1785011712750-431719580.png)

*2 copies capture wrap-around shapes; extra full copies only help when the whole array sums positive*

---

## 4. Understand with Examples

### Example: arr = [1,2], k = 3

| Step | Result | Why |
|---|---|---|
| Repeated 3 times: [1,2,1,2,1,2]. Total sum of arr: 3 (positive) | Best subarray on 2 copies: 6 (the whole [1,2,1,2]). Extra copies (k-2=1): +3 | Since totalSum > 0, one extra full copy of arr adds its entire sum |
| Answer | 9 | 6 + 3 = 9, matching the sum of the entire repeated array, since every element here is positive |

### Example: arr = [1,-2,1], k = 5

| Step | Result | Why |
|---|---|---|
| Total sum of arr: 0 (neither positive nor negative) | Extra copies contribute nothing (0 * anything = 0) | Since totalSum is not strictly positive, no benefit comes from extra full copies |
| Best subarray on 2 copies: [1,1] found by wrapping across the seam, sum 2 | Best subarray: 2 | This is the best achievable regardless of how many times arr repeats, since extra copies never help here |
| Answer | 2 | The 2-copy Kadane's result alone gives the final answer |

### Edge case: arr = [-1,-2], k = 7 (all negative)

When every element of arr is negative, the best possible subarray sum is itself negative (or, treating the empty subarray as a valid zero-sum baseline, exactly 0). Since the problem specifies returning 0 rather than a negative result, initializing Kadane's running/best values to 0 (instead of the standard nums[0]) naturally produces the correct floor.

---

## 5. How Should We Think?

Before ever considering constructing the full k-times-repeated array, notice that any interesting subarray shape can be captured using just a small, fixed number of copies of arr.

> 💡 **Building the Intuition**
> 
> Observation 1: A subarray of the repeated array either stays entirely within roughly one-and-a-bit copies of arr (possibly wrapping across a single seam between two copies), or it spans several FULL copies of arr in the middle, plus partial copies at each end.  
>   
> Observation 2: Any wrap-around shape is already fully captured by running standard Kadane's Algorithm on just 2 concatenated copies of arr, since 2 copies contain every possible "wraps across one seam" subarray shape.  
>   
> Observation 3: If arr's total sum is positive, including MORE full copies in the middle of a long subarray can only help (each additional full copy adds a positive amount); if totalSum is zero or negative, extra full copies never help and should be excluded entirely.  
>   
> Observation 4: So the final answer is: run Kadane's on 2 copies of arr, and if k > 2 and totalSum > 0, add (k - 2) * totalSum to account for every additional full copy beyond the first two.  
>   
> Recognizing that only 2 physical copies are ever needed (with any additional benefit expressible as a simple multiplication) is what avoids ever constructing the actual, potentially enormous, k-times-repeated array.

This reuses standard Kadane's Algorithm directly on a small, doubled array, combined with a simple arithmetic adjustment for any additional full copies, entirely avoiding the need to construct or scan the true k-times-repeated array.

---

## 6. Brute Force Solution

Literally construct the full k-times-repeated array, then run standard Kadane's-style scanning directly over it.

### Step by step algorithm

- Build the full array by repeating arr exactly k times.
- For every possible starting index in this (potentially enormous) array, extend forward and track the maximum running sum.

**python**

```python
def k_concatenation_max_sum(arr, k):
    MOD = 10**9 + 7
    full = arr * k                                                          # literally build the fully repeated array
    n = len(full)
    best = 0
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += full[end]                                             # extend the subarray by one and recompute its sum directly
            best = max(best, total)
    return best % MOD


if __name__ == "__main__":
    print(k_concatenation_max_sum([1, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int kConcatenationMaxSum(int[] arr, int k) {
        final int MOD = 1_000_000_007;
        int n = arr.length * k;
        int[] full = new int[n];
        for (int i = 0; i < n; i++) full[i] = arr[i % arr.length];                 // literally build the fully repeated array
        long best = 0;
        for (int start = 0; start < n; start++) {
            long total = 0;
            for (int end = start; end < n; end++) {
                total += full[end];                                                // extend the subarray by one and recompute its sum directly
                best = Math.max(best, total);
            }
        }
        return (int) (best % MOD);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.kConcatenationMaxSum(new int[]{1, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int kConcatenationMaxSum(vector<int>& arr, int k) {
    const long long MOD = 1000000007;
    int n = (int)arr.size() * k;
    vector<int> full(n);
    for (int i = 0; i < n; i++) full[i] = arr[i % arr.size()];                   // literally build the fully repeated array
    long long best = 0;
    for (int start = 0; start < n; start++) {
        long long total = 0;
        for (int end = start; end < n; end++) {
            total += full[end];                                                  // extend the subarray by one and recompute its sum directly
            best = max(best, total);
        }
    }
    return (int)(best % MOD);
}

int main() {
    vector<int> arr = {1, 2};
    cout << kConcatenationMaxSum(arr, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- The full array is constructed explicitly using modulo indexing into arr, since this brute force does not yet exploit the repeating structure.
- best is initialized to 0, allowing the empty subarray as a valid baseline, matching this problem's specific requirement to return 0 rather than a negative result.
- The final modulo operation is applied only once, at the very end, since intermediate sums here stay small enough not to require it during accumulation (though for very large k, care must be taken; the optimized solution below applies modulo only after the closed-form multiplication, avoiding this issue entirely by never summing k full copies directly).

---

## 7. Analyze the Brute Force

Every possible subarray of the fully constructed repeated array is checked directly, so the correct maximum is always found, at the cost of actually building and scanning an enormous array.

> **Time and Space Complexity**
> 
> **Time:** O((n * k) squared) in the worst case, since the repeated array has length n * k, and a full double loop scans it.  
> **Space:** O(n * k) to store the fully constructed repeated array, which can be prohibitively large.

**Limitation:** physically constructing and scanning the full repeated array ignores that any interesting subarray shape is already captured using just 2 copies of arr, with any further benefit expressible as a simple closed-form multiplication.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force builds and scans the entire k-times-repeated array. Instead, run standard Kadane's Algorithm on just 2 concatenated copies of arr (capturing every possible wrap-around subarray shape), initializing both the running and best values to 0 so the empty subarray serves as a valid zero-sum floor. Then, since additional full copies beyond the first two only ever help when arr's total sum is positive, add (k - 2) * totalSum to the 2-copy result exactly when that condition holds. Finally, apply the modulo operation to the result.

Compute totalSum of arr. Build doubled as 2 concatenated copies of arr (or just arr itself if k == 1). Run Kadane's Algorithm on doubled, with both running and best values starting at 0. If k > 2 and totalSum > 0, add (k - 2) * totalSum to the result. Return the result modulo 10^9 + 7.

---

## 9. Optimized Solution

Run Kadane's Algorithm on just 2 copies of arr, then add extra full copies' contribution only when it helps.

### Dry run for arr = [1,-2,1], k = 5 (totalSum = 0, doubled = [1,-2,1,1,-2,1])

| x | current = max(x, current+x) | best |
|---|---|---|
| 1 | max(1, 0+1=1) = 1 | 1 |
| -2 | max(-2, 1-2=-1) = -1 | 1 |
| 1 | max(1, -1+1=0) = 1 | 1 |
| 1 | max(1, 1+1=2) = 2 | 2 |
| -2 | max(-2, 2-2=0) = 0 | 2 |
| 1 | max(1, 0+1=1) = 1 | 2 |

> **Combining the result**
> 
> Kadane's on 2 copies gives best = 2. Since totalSum = 0 is not strictly positive, no extra copies contribute (0 * (k-2) = 0 regardless of k). Final answer: 2, matching the expected output.

**python**

```python
def k_concatenation_max_sum(arr, k):
    MOD = 10**9 + 7

    def kadane_max(nums):
        best = 0                                                            # starting at 0 (not nums[0]) makes the empty subarray a valid, zero-sum baseline
        current = 0
        for x in nums:
            current = max(x, current + x)
            best = max(best, current)
        return best

    total_sum = sum(arr)
    doubled = arr if k == 1 else arr + arr                                 # 2 copies are enough to capture any wrap-around subarray shape
    best = kadane_max(doubled)
    if k > 2 and total_sum > 0:
        best += (k - 2) * total_sum                                        # extra full copies only ever help if the whole array's sum is positive
    return best % MOD


if __name__ == "__main__":
    print(k_concatenation_max_sum([1, -2, 1], 5))
```

**java**

```java
import java.util.*;

public class Main {
    int kConcatenationMaxSum(int[] arr, int k) {
        final int MOD = 1_000_000_007;
        long totalSum = 0;
        for (int x : arr) totalSum += x;
        int[] doubled;
        if (k == 1) {
            doubled = arr;
        } else {
            doubled = new int[arr.length * 2];                                     // 2 copies are enough to capture any wrap-around subarray shape
            System.arraycopy(arr, 0, doubled, 0, arr.length);
            System.arraycopy(arr, 0, doubled, arr.length, arr.length);
        }
        long best = 0;                                                              // starting at 0 (not arr[0]) makes the empty subarray a valid, zero-sum baseline
        long current = 0;
        for (int x : doubled) {
            current = Math.max(x, current + x);
            best = Math.max(best, current);
        }
        if (k > 2 && totalSum > 0) {
            best += (long)(k - 2) * totalSum;                                        // extra full copies only ever help if the whole array's sum is positive
        }
        return (int) (best % MOD);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.kConcatenationMaxSum(new int[]{1, -2, 1}, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int kConcatenationMaxSum(vector<int>& arr, int k) {
    const long long MOD = 1000000007;
    long long totalSum = 0;
    for (int x : arr) totalSum += x;
    vector<int> doubled = arr;
    if (k > 1) doubled.insert(doubled.end(), arr.begin(), arr.end());              // 2 copies are enough to capture any wrap-around subarray shape
    long long best = 0;                                                            // starting at 0 (not arr[0]) makes the empty subarray a valid, zero-sum baseline
    long long current = 0;
    for (int x : doubled) {
        current = max((long long)x, current + x);
        best = max(best, current);
    }
    if (k > 2 && totalSum > 0) {
        best += (long long)(k - 2) * totalSum;                                     // extra full copies only ever help if the whole array's sum is positive
    }
    return (int)(best % MOD);
}

int main() {
    vector<int> arr = {1, -2, 1};
    cout << kConcatenationMaxSum(arr, 5) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single Kadane's pass over just 2 copies of arr (length 2n), regardless of how large k is.  
> **Space:** O(n) for the doubled array.

### Why This Works

Any subarray spanning multiple copies of arr can be decomposed into: a suffix of one copy, some number of complete full copies, and a prefix of another copy. The best possible "suffix + prefix" combination (wrapping across exactly one seam) is already found by running Kadane's on 2 concatenated copies. Any additional complete copies beyond that only ever add value when arr's own total sum is positive (adding a non-positive-sum copy could never help), which is exactly why the (k-2)*totalSum term is included only under that condition.

| Case | What happens |
|---|---|
| k == 1 | Only a single copy of arr exists; run Kadane's directly on arr itself, no doubling needed |
| k >= 2 and totalSum <= 0 | Run Kadane's on 2 copies of arr; no benefit from additional copies |
| k > 2 and totalSum > 0 | Run Kadane's on 2 copies of arr, then add (k - 2) * totalSum for the extra full copies |

### Code walkthrough

- kadaneMax initializes both current and best to 0 (not arr[0]), specifically to make the empty subarray a valid zero-sum floor, matching this problem's "return 0 if negative" requirement.
- doubled is built as exactly 2 copies (or 1, if k == 1), never scaling with k itself, keeping the whole computation's size independent of k.
- The modulo operation is applied only once, to the final combined result, after all additions are complete.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (build and scan the full repeated array) | O((n * k) squared) | O(n * k) | Physically constructs and scans the entire k-times-repeated array |
| Optimized (Kadane's on 2 copies + closed-form extra copies) | O(n) | O(n) | Independent of k entirely, aside from the O(1) arithmetic adjustment |

---

## 11. Key Takeaways

The key insight is that only 2 physical copies of arr are ever needed to capture every possible wrap-around subarray shape, with any benefit from additional full copies expressible as a simple closed-form multiplication, entirely avoiding dependence on k in both time and space.

### Common mistakes

- Actually constructing or attempting to iterate over k copies of arr, which becomes intractable for large k (up to 10^5), even though only 2 copies are ever truly needed.
- Forgetting the totalSum > 0 condition before adding (k-2)*totalSum, which would incorrectly add a negative or zero contribution when extra copies don't actually help.
- Initializing Kadane's running/best values to arr[0] instead of 0, which would produce a negative result for all-negative arrays instead of this problem's required floor of 0.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k == 1 | Only a single copy of arr is ever considered; standard Kadane's applies directly |
| arr is entirely negative | The answer is 0, thanks to Kadane's running/best values being initialized to 0 |
| totalSum is very large and k is large | The modulo operation, applied once at the end, correctly keeps the result within the required range |

### Interview tips

- Explicitly justify why 2 copies (not k copies) suffice, and why the extra-copies term requires totalSum > 0, since both of these justifications are the crux of why this solution is correct and independent of k's magnitude.

> **If The Interviewer Says This, Think This**
> 
> "Maximum subarray sum of an array repeated k times" points toward running Kadane's Algorithm on just 2 concatenated copies, then adding a closed-form (k-2)*totalSum adjustment only when the whole array's sum is positive.

### Interview Follow-up Questions

- Why specifically 2 copies, and not 3 or more? 2 copies are sufficient because any subarray spanning more than 2 copies can be decomposed into a suffix of the first, some number of full copies (accounted for separately via the closed-form term), and a prefix of the last; 2 copies alone already capture every possible "wraps across exactly one seam" shape.
- How would you handle potential overflow before applying the modulo? Using a 64-bit (long/long long) accumulator for best and the (k-2)*totalSum term prevents overflow before the final modulo is applied, since totalSum * k can be very large.
- What if arr itself could be extremely large (not just k)? The core technique is unaffected, since the algorithm's cost depends only on arr's length (via the O(n) Kadane's pass on 2 copies), never on k.

### Pattern Connections

- Builds directly on standard Kadane's Algorithm, combined with the "closed-form extra copies" trick reusable whenever a problem describes a huge, exactly-repeating structure that would be intractable to construct directly.

> **Complexity Summary**
> 
> Brute force: O((n * k) squared) time, O(n * k) space.  
> Optimized (Kadane's on 2 copies + closed-form extra copies): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Standard Kadane's Algorithm on 2 concatenated copies of arr, plus a closed-form adjustment for additional full copies
- **Core Idea:** Only 2 copies are ever needed to capture wrap-around shapes; extra full copies only help (and are added via simple multiplication) when the array's total sum is positive
- **Time:** O(n), independent of k
- **Space:** O(n), independent of k
- **Most Important Observation:** A huge, exactly-repeating structure can often be reasoned about using just a small, fixed number of copies, with the remainder expressed as simple arithmetic
- **Interview Difficulty:** Hard
- **One-line memory trick:** Kadane's on 2 copies, plus (k-2)*totalSum if totalSum > 0 and k > 2

---

# Practice in the code editor

## Problem

Given an integer array arr and an integer k, modify the array by repeating it k times.

For example, if arr = [1, 2] and k = 3 then the modified array will be [1, 2, 1, 2, 1, 2].

Return the maximum subarray sum in the modified array. A subarray is a contiguous part of the array. It may lie inside one copy of arr, it may cross the boundary between two neighbouring copies (the end of one copy followed by the start of the next), and it may cover several whole copies.

Note that the length of the subarray can be 0, and its sum in that case is 0. So if every non-empty subarray has a negative sum, the answer is 0.

As the answer can be very large, return it modulo 10^9 + 7. The modulo is applied to the true maximum sum, which is never negative.

Input format: The first line contains two integers n and k, where n is the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: Print a single integer, the maximum subarray sum of the modified array modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  arr = [1,2], k = 3
Output: 9
```

The modified array is [1,2,1,2,1,2]. Every element is positive, so the best subarray is the whole array with sum 1 + 2 + 1 + 2 + 1 + 2 = 9.
**Example 2**

```
Input:  arr = [1,-2,1], k = 5
Output: 2
```

The modified array is [1,-2,1,1,-2,1,1,-2,1,...]. One copy sums to 0, so taking more whole copies never helps. The best subarray is [1,1], the last element of one copy followed by the first element of the next copy, with sum 2.
**Example 3**

```
Input:  arr = [-1,-2], k = 7
Output: 0
```

Every element is negative, so every non-empty subarray has a negative sum. The empty subarray with sum 0 is the best choice.

## Constraints

- `1 <= arr.length <= 10^5`
- `1 <= k <= 10^5`
- `-10^4 <= arr[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Never construct the full k-times-repeated array; only 2 concatenated copies of arr are ever needed to capture any wrap-around subarray shape.

</details>

<details><summary>Hint 2</summary>

Run Kadane's Algorithm on 2 copies of arr, initializing both the running value and the best value to 0 (not arr[0]), so the empty subarray serves as a valid zero-sum floor.

</details>

<details><summary>Hint 3</summary>

If k > 2 and arr's total sum is positive, add (k - 2) * totalSum to account for additional full copies, since extra copies only ever help when the total sum is positive.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the maximum subarray sum of arr repeated k times, modulo
    // 10^9 + 7 (or 0 if the best possible sum would be negative).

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum subarray sum of arr repeated k times, modulo
        // 10^9 + 7 (or 0 if the best possible sum would be negative).
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum subarray sum of arr repeated k times, modulo
    # 10^9 + 7 (or 0 if the best possible sum would be negative).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum subarray sum of arr repeated k times, modulo
// 10^9 + 7 (or 0 if the best possible sum would be negative).

```

## Sample test cases

**Test 1**

Input:

```
2 3
1 2
```

Expected output:

```
9
```
**Test 2**

Input:

```
3 5
1 -2 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
2 7
-1 -2
```

Expected output:

```
0
```

