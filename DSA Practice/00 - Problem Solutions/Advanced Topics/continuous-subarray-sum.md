# Continuous Subarray Sum

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: prefix-sum, hash-table · Category: Advanced Topics

> Brute force to optimized: summing every subarray directly versus tracking prefix sums modulo k and detecting a repeated remainder at least 2 indices apart.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/continuous-subarray-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/continuous-subarray-sum

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return true if nums has a contiguous subarray of size at least 2 whose elements sum to a multiple of k (0 is considered a multiple of every k), and false otherwise.

![](../images/continuous-subarray-sum/1785406194239-953742602.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, k |
| Output | true if a qualifying subarray exists, false otherwise |
| Goal | Decide this without checking every subarray's sum directly |
| Constraints | 1 <= nums.length <= 100000; 0 <= nums[i] <= 100000000; 0 <= k <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A subarray sum being "a multiple of k" is really a statement about remainders | Track prefix sums modulo k instead of the raw prefix sums |
| Two prefix sums with the SAME remainder mean everything between them sums to a multiple of k | A hashmap remembering the first index each remainder was seen at |

---

## 3. Understand the Problem

Determine whether some contiguous stretch of at least 2 elements in nums adds up to an exact multiple of k.

> **Analogy: Finding Two Odometer Readings That Land on the Same Lap Marker**
> 
> Picture a circular track of length k, and a running total distance traveled marked at every step, wrapped around the track. If the running total lands on the exact same point on the track at two different steps, the distance traveled between those two steps is a whole number of complete laps, an exact multiple of k.

![](../images/continuous-subarray-sum/1785406196359-409772095.png)

*A subarray sums to a multiple of k exactly when two prefix sums share the same remainder*

---

## 4. Understand with Examples

### Example: nums = [23, 2, 4, 6, 7], k = 6

The subarray [23,2,4] sums to 29... actually [2,4] sums to 6, an exact multiple of 6, so the answer is true.

### Example: nums = [23, 2, 6, 4, 7], k = 6

The subarray [23,2,6,4,7] sums to 42, and 42 is a multiple of 6, so the answer is true.

### Edge case: k = 0

Since only 0 itself is a multiple of 0, a qualifying subarray must sum to exactly 0, meaning it must consist of consecutive zeros of length at least 2.

---

## 5. How Should We Think?

Before summing every subarray directly, notice that "sums to a multiple of k" is a statement purely about remainders when divided by k, not about the actual sum value.

> 💡 **Building the Intuition**
> 
> Observation 1: A subarray from index i plus 1 to j sums to prefix[j] minus prefix[i]; this difference is a multiple of k exactly when prefix[j] and prefix[i] have the SAME remainder modulo k.  
>   
> Observation 2: So instead of tracking prefix sums directly, tracking prefix sums MODULO k is enough, and a repeated remainder at two positions signals a qualifying subarray between them.  
>   
> Observation 3: Remembering only the FIRST index each remainder was seen at (not every occurrence) maximizes the distance between any repeat, which is exactly what is needed since the subarray must have length at least 2.  
>   
> Observation 4: Seeding the hashmap with remainder 0 mapped to index -1 (representing an empty prefix before the array starts) correctly handles subarrays starting from index 0.

This leads to walking the array once, tracking the running sum modulo k, and checking a hashmap for whether that remainder has been seen at least 2 indices earlier.

---

## 6. Brute Force Solution

Check every subarray of length at least 2 directly, summing it and testing divisibility by k.

### Step by step algorithm

- For every starting index i, and every ending index j at least one position after i, sum nums[i..j] directly.
- If that sum is a multiple of k (careful with k equal to 0), return true immediately.
- If no subarray qualifies, return false.

![](../images/continuous-subarray-sum/1785406197809-197729073.png)

*Brute force flow: sum every subarray of length at least 2 directly, check divisibility*

**python**

```python
def check_subarray_sum(nums, k):
    n = len(nums)
    for i in range(n):
        total = nums[i]
        for j in range(i + 1, n):
            total += nums[j]                     # recompute the sum for every subarray
            if k == 0:
                if total == 0:
                    return True
            elif total % k == 0:
                return True
    return False
```

**java**

```java
public class Main {
    static boolean checkSubarraySum(int[] nums, int k) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            long total = nums[i];
            for (int j = i + 1; j < n; j++) {
                total += nums[j];                   // recompute the sum for every subarray
                if (k == 0 ? total == 0 : total % k == 0) return true;
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool checkSubarraySum(vector<int>& nums, int k) {
    int n = nums.size();
    for (int i = 0; i < n; i++) {
        long long total = nums[i];
        for (int j = i + 1; j < n; j++) {
            total += nums[j];                        // recompute the sum for every subarray
            if (k == 0 ? total == 0 : total % k == 0) return true;
        }
    }
    return false;
}
```

### Why the code is written this way

- Every subarray of length at least 2 is checked directly, with its sum built incrementally as j grows.
- k equal to 0 is special-cased, since checking divisibility by 0 is undefined; only an exact sum of 0 counts.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of start and end indices is examined.  
> **Space:** O(1).

**Limitation:** most subarray sums share the same remainder modulo k as some earlier prefix sum, but the brute force never tracks or reuses that information, re-summing from scratch for every starting index.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-summing every subarray is wasteful: a subarray sums to a multiple of k exactly when its two boundary prefix sums share the same remainder modulo k, a fact that can be checked with a single hashmap lookup instead of a fresh sum.  
>   
> What to track while sweeping: the running prefix sum modulo k, and a hashmap remembering the FIRST index each remainder was seen at.  
>   
> Why only the first occurrence matters: keeping the earliest index for each remainder maximizes the distance to any later repeat, giving the best chance of satisfying the "length at least 2" requirement, and is sufficient since any later repeat is at least as far as the first one.  
>   
> The core idea: sweep once, tracking the running remainder, and return true the moment a remainder repeats at least 2 indices later than its first occurrence.

Seed a hashmap with remainder 0 at index -1. Sweep through nums, maintaining a running sum modulo k. If the current remainder has been seen before, check whether the current index is at least 2 more than the remembered index; if so, return true. Otherwise, if this remainder is new, record its index (only the first time it is seen).

---

## 9. Optimized Solution

### Dry run for nums = [23, 2, 4, 6, 7], k = 6

| Index | Running sum | Remainder mod 6 | Seen before? |
|---|---|---|---|
| -1 (seed) | 0 | 0 | recorded at index -1 |
| 0 (23) | 23 | 5 | new, recorded at index 0 |
| 1 (2) | 25 | 1 | new, recorded at index 1 |
| 2 (4) | 29 | 5 | seen at index 0; 2 - 0 = 2 >= 2, return true |

![](../images/continuous-subarray-sum/1785406199234-691415300.png)

*Optimized flow: track the running remainder, check the hashmap for a distant repeat*

**python**

```python
def check_subarray_sum(nums, k):
    seen = {0: -1}                        # remainder -> first index seen (seed: empty prefix at -1)
    total = 0
    for i, x in enumerate(nums):
        total += x
        rem = total % k if k != 0 else total
        if rem in seen:
            if i - seen[rem] >= 2:              # far enough apart to have length at least 2
                return True
        else:
            seen[rem] = i
    return False
```

**java**

```java
import java.util.*;

public class Main {
    static boolean checkSubarraySum(int[] nums, int k) {
        Map<Long, Integer> seen = new HashMap<>();
        seen.put(0L, -1);                     // seed: empty prefix at index -1
        long total = 0;
        for (int i = 0; i < nums.length; i++) {
            total += nums[i];
            long rem = k != 0 ? total % k : total;
            if (seen.containsKey(rem)) {
                if (i - seen.get(rem) >= 2) return true;    // far enough apart
            } else {
                seen.put(rem, i);
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool checkSubarraySum(vector<int>& nums, int k) {
    unordered_map<long long,int> seen;
    seen[0] = -1;                             // seed: empty prefix at index -1
    long long total = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        total += nums[i];
        long long rem = k != 0 ? total % k : total;
        auto it = seen.find(rem);
        if (it != seen.end()) {
            if (i - it->second >= 2) return true;             // far enough apart
        } else {
            seen[rem] = i;
        }
    }
    return false;
}
```

### Why This Works

If two prefix sums share the same remainder modulo k, their difference, the subarray between them, is exactly divisible by k. Recording only the FIRST index each remainder appears at ensures that any later repeat is checked against the earliest possible partner, maximizing the chance of the required length-2 gap, and any valid pair will be caught this way since if a later occurrence also repeats, the first occurrence is at least as far away.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass with O(1) average hashmap operations.  
> **Space:** O(min(n, k)), since at most k distinct remainders can exist.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (sum every subarray directly) | O(n squared) | O(1) | Correct, but ignores the remainder-repetition shortcut. |
| Optimized (running remainder plus hashmap) | O(n) | O(min(n, k)) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

The key insight is reducing "sums to a multiple of k" down to "two prefix sums share the same remainder modulo k," turning a subarray-sum search into a simple repeated-remainder detection problem solvable with a single hashmap sweep.

### Common Mistakes

- Forgetting the length-at-least-2 requirement, and returning true for any repeated remainder regardless of distance.
- Not seeding the hashmap with remainder 0 at index -1, which would miss valid subarrays starting at index 0.
- Mishandling k equal to 0, where checking a remainder via modulo is undefined; only an exact sum of 0 should count.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 0 | Only two or more consecutive zeros qualify. |
| A subarray sum of exactly 0 with k nonzero | 0 is always a multiple of any nonzero k, so it always qualifies. |

### Interview Tips

Explaining the reduction, "same remainder at two prefix positions means the subarray between them is a multiple of k", up front is the clearest way to justify the hashmap-based approach before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid summing every subarray"**, think: track the running sum modulo k, and look for a repeated remainder far enough apart.

### Interview Follow-up Questions

- How would you find the actual subarray (not just whether one exists) once a qualifying pair of remainders is found?
- How does this technique generalize to finding the LONGEST subarray summing to a multiple of k?

### Pattern Connections

- Subarray Sum Equals K, the same prefix-sum-plus-hashmap technique, applied to an exact target instead of a modular one.
- Any "two prefix values sharing a property" counting or existence problem.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized running-remainder approach runs in O(n) time. Space is O(1) for the brute force and O(min(n, k)) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** prefix sums tracked modulo k, detecting a repeated remainder at least 2 indices apart.
- **Core Idea:** a subarray sums to a multiple of k exactly when two prefix sums share the same remainder modulo k; track the first index of each remainder and check the gap on any repeat.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(min(n, k)) for the optimized approach.
- **Most Important Observation:** "sums to a multiple of k" reduces entirely to matching remainders between two prefix sums.
- **Interview Difficulty:** the reduction itself is the key insight; correctly handling the length-2 requirement and k = 0 are the tricky details.
- **One line memory trick:** same remainder at two prefixes, far enough apart, means a multiple of k lies between them.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return true if nums has a good subarray or false otherwise.

A good subarray is a subarray where:
- its length is at least two, and
- the sum of the elements of the subarray is a multiple of k.

Note that:
- A subarray is a contiguous part of the array.
- An integer x is a multiple of k if there exists an integer n such that x = n * k. 0 is always a multiple of k.

Input format: the first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: print true if a good subarray exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [23,2,4,6,7], k = 6
Output: true
```

[2, 4] is a continuous subarray of size 2 whose elements sum up to 6.
**Example 2**

```
Input:  nums = [23,2,6,4,7], k = 6
Output: true
```

[23, 2, 6, 4, 7] is a continuous subarray of size 5 whose elements sum up to 42. 42 is a multiple of 6 because 42 = 7 * 6 and 7 is an integer.
**Example 3**

```
Input:  nums = [23,2,6,4,7], k = 13
Output: false
```

No subarray of length at least 2 has a sum that is a multiple of 13.

## Constraints

- `1 <= nums.length <= 10^5`
- `0 <= nums[i] <= 10^9`
- `0 <= sum(nums[i]) <= 2^31 - 1`
- `1 <= k <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

A subarray sums to a multiple of k exactly when its two boundary prefix sums share the same remainder modulo k.

</details>

<details><summary>Hint 2</summary>

Track the running sum modulo k, and remember the first index each remainder was seen at.

</details>

<details><summary>Hint 3</summary>

Return true the moment a remainder repeats at least 2 indices after its first occurrence.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print "true" if a subarray of length >= 2 sums to a multiple of k, otherwise "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print "true" if a subarray of length >= 2 sums to a multiple of k, otherwise "false".
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" if a subarray of length >= 2 sums to a multiple of k, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" if a subarray of length >= 2 sums to a multiple of k, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
5 6
23 2 4 6 7
```

Expected output:

```
true
```
**Test 2**

Input:

```
5 6
23 2 6 4 7
```

Expected output:

```
true
```

