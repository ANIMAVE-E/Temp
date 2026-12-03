# Maximum Size Subarray Sum Equals k

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: prefix-sum · Category: Prefix Sum

> Walks through finding the longest subarray summing to k, from an O(n squared) brute force scan to an O(n) prefix sum and earliest-index hash map solution.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-size-subarray-sum-equals-k  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-size-subarray-sum-equals-k

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return the maximum length of a contiguous subarray that sums to exactly k. If no such subarray exists, return 0.

![](../images/maximum-size-subarray-sum-equals-k/1784991039518-365804221.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of integers that may include negatives, zero, and positives, plus an integer k, the target sum. |
| Output | A single integer, the length of the longest contiguous subarray whose sum equals k, or 0 if none exists. |
| Goal | Find the maximum length among all subarrays that sum exactly to k, not just whether one exists. |
| Constraints | 1 <= nums.length <= 2 * 10^5, and both nums[i] and k can be negative, zero, or positive. |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array can contain negative numbers, so a shrink-when-too-big sliding window cannot safely decide which direction to move. | Prefix sum: express any subarray sum as a difference of two running totals instead of re-scanning the array. |
| The question asks for the maximum length subarray, not whether one exists or how many there are. | A hash map keyed by prefix sum value, storing the earliest index that value was seen, since an earlier start always gives a longer subarray. |
| A subarray summing to k exists between two positions whose prefix sums differ by exactly k. | Seed the map with prefix sum 0 at index -1, so a subarray starting at index 0 is also captured correctly. |

---

## 3. Understand the Problem

Given an integer array **nums** and an integer **k**, find the length of the longest contiguous subarray whose elements sum to exactly k. If there is no such subarray, the answer is 0.

> **Analogy: The Longest Hiking Stretch With an Exact Net Elevation Change**
> 
> Think of nums as a log of daily elevation changes on a hike. Walking from the very first day a particular running elevation total was ever seen up to the current day gives the longest stretch whose net change works out to exactly k feet, so it pays to remember only the earliest day each running total was seen, never a later one.

![](../images/maximum-size-subarray-sum-equals-k/1784991043544-603712299.png)

*Longest stretch anchored to the earliest matching running total*

---

## 4. Understand with Examples

### Example: nums = [1, -1, 5, -2, 3], k = 3

| Index j | Prefix sum | Why |
|---|---|---|
| seed | 0 | The map is initialized with prefix sum 0 at index -1, so a subarray starting at index 0 can still be matched. |
| 0 | 1 | Prefix sum minus k equals 1 - 3 = -2, which is not in the map, so no match yet; the map now also stores 1 at index 0. |
| 1 | 0 | Prefix sum returns to 0; prefix sum minus k equals -3, not in the map. Since 0 is already stored at index -1, that earliest index is kept unchanged. |
| 2 | 5 | Prefix sum minus k equals 5 - 3 = 2, not in the map, so no match yet; the map now also stores 5 at index 2. |
| 3 | 3 | Prefix sum minus k equals 3 - 3 = 0, which is in the map at index -1, giving length 3 - (-1) = 4, the new maximum. |
| 4 | 6 | Prefix sum minus k equals 6 - 3 = 3, which is in the map at index 3, giving length 4 - 3 = 1, smaller than the current best of 4. |

### Example: nums = [-2, -1, 2, 1], k = 1

| Index j | Prefix sum | Why |
|---|---|---|
| seed | 0 | The map is initialized with prefix sum 0 at index -1, so a subarray starting at index 0 can still be matched. |
| 0 | -2 | Prefix sum minus k equals -2 - 1 = -3, not in the map, so no match yet; the map now also stores -2 at index 0. |
| 1 | -3 | Prefix sum minus k equals -3 - 1 = -4, not in the map, so no match yet; the map now also stores -3 at index 1. |
| 2 | -1 | Prefix sum minus k equals -1 - 1 = -2, which is in the map at index 0, giving length 2 - 0 = 2, the new maximum. |
| 3 | 0 | Prefix sum minus k equals 0 - 1 = -1, which is in the map at index 2, giving length 3 - 2 = 1, smaller than the current best of 2. |

### Edge case: nums = [1, 2, 3], k = 7

No contiguous subarray of nums sums to exactly 7 (the possible sums are 1, 3, 6, 2, 5, and 3), so the answer is **0**, confirming why the map must actually be checked for a match rather than assumed to exist.

---

## 5. How Should We Think?

It helps to ask why a sliding window, which works well on an all positive version of this problem, breaks down here, and what has to change to still answer in a single pass.

> 💡 **Building the Intuition**
> 
> Observation 1: If every value in nums were guaranteed non negative, a sliding window that grows to include more elements and shrinks from the left whenever the sum overshoots k would work, since the running sum only ever moves in one direction as the window changes.  
>   
> Observation 2: Because negative numbers are allowed, growing the window does not always increase the sum and shrinking it does not always decrease it, so a sliding window has no reliable way to decide which side to move, ruling it out entirely.  
>   
> Observation 3: The sum of a subarray from index i + 1 to j equals the prefix sum up to j minus the prefix sum up to i, so a subarray summing to k ending at j exists whenever some earlier prefix sum equals the current prefix sum minus k, exactly the kind of lookup a hash map answers in constant time.  
>   
> Observation 4: Since the goal is the maximum length, and not just whether a match exists or how many matches exist, the map should store only the earliest index at which each prefix sum value was first seen; the earliest start always yields the longest subarray for that prefix sum value, confirmed by tracing nums = [1, -1, 5, -2, 3] with k = 3, where the seeded prefix sum 0 at index -1 is exactly what produces the maximum length of 4.

Recognizing a subarray sum as the difference between two prefix sums, and keeping only the earliest index for each prefix sum value, is what turns this into a single pass, constant time lookup per position while still handling negative numbers correctly.

---

## 6. Brute Force Solution

Check every contiguous subarray directly, keeping a running sum as the subarray grows from each starting index, and track the longest length seen whenever that running sum equals k.

### Step by step algorithm

- Initialize maxLen to 0.
- For each starting index i from 0 to n - 1, reset a running sum to 0.
- For each ending index j from i to n - 1, add nums[j] to the running sum.
- Whenever the running sum equals k, update maxLen to the larger of maxLen and j - i + 1.
- After checking every pair of start and end indices, return maxLen.

**python**

```python
def max_subarray_len_brute_force(nums, k):
    n = len(nums)
    max_len = 0
    for i in range(n):
        running_sum = 0
        for j in range(i, n):
            running_sum += nums[j]
            if running_sum == k:
                max_len = max(max_len, j - i + 1)
    return max_len


if __name__ == "__main__":
    nums = [1, -1, 5, -2, 3]
    k = 3
    result = max_subarray_len_brute_force(nums, k)
    print(result)
```

**java**

```java
import java.util.*;

public class Main {
    public int maxSubArrayLenBruteForce(int[] nums, int k) {
        int n = nums.length;
        int maxLen = 0;
        for (int i = 0; i < n; i++) {
            int runningSum = 0;
            for (int j = i; j < n; j++) {
                runningSum += nums[j];
                if (runningSum == k) {
                    maxLen = Math.max(maxLen, j - i + 1);
                }
            }
        }
        return maxLen;
    }

    public static void main(String[] args) {
        int[] nums = {1, -1, 5, -2, 3};
        int k = 3;
        Main solution = new Main();
        System.out.println(solution.maxSubArrayLenBruteForce(nums, k));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubArrayLenBruteForce(vector<int>& nums, int k) {
    int n = nums.size();
    int maxLen = 0;
    for (int i = 0; i < n; i++) {
        int runningSum = 0;
        for (int j = i; j < n; j++) {
            runningSum += nums[j];
            if (runningSum == k) {
                maxLen = max(maxLen, j - i + 1);
            }
        }
    }
    return maxLen;
}

int main() {
    vector<int> nums = {1, -1, 5, -2, 3};
    int k = 3;
    cout << maxSubArrayLenBruteForce(nums, k) << endl;
    return 0;
}
```

### Why the code is written this way

- Restarting the running sum at each new starting index, instead of recomputing a sum from scratch for every pair, keeps this at O(n squared) time rather than O(n cubed).
- Using j - i + 1 for the length, updated only when the running sum exactly equals k, correctly tracks the longest matching subarray instead of just detecting whether one exists.
- No early exit is applied, since a longer matching subarray could still appear later even after an earlier match has already been found.

---

## 7. Analyze the Brute Force

Every contiguous subarray is directly summed and compared against k, so the longest subarray that sums to k is guaranteed to be found, regardless of any negative values in nums.

> **Time and Space Complexity**
> 
> Time Complexity: O(n squared), since every pair of start and end indices is examined. Space Complexity: O(1), since only a running sum and the best length seen so far are stored.

**Limitation:** this approach re-examines overlapping subarrays from scratch for every starting index, without reusing any of the running sum work already done for earlier starting indices, which becomes wasteful once n grows large.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force wastes effort by restarting the running sum at every new starting index, even though the running total up to any index has already been computed once during an earlier pass.  
>   
> The key insight is that the sum of nums from index i + 1 to j is just the prefix sum up to j minus the prefix sum up to i, so instead of recomputing sums, a single forward pass can compute the prefix sum once at each index and ask a hash map whether prefix sum minus k has been seen before.  
>   
> Because the goal is the maximum length rather than a count, the map must store the earliest index each prefix sum value was first seen, since reusing that earliest index, rather than the most recent one, always produces the longest possible subarray for a given prefix sum minus k value.

This turns an O(n squared) nested scan into a single O(n) pass, with the hash map trading a small amount of extra space for a constant time lookup at every position.

---

## 9. Optimized Solution

Keep a hash map from prefix sum value to the earliest index at which it occurred, seeded with prefix sum 0 at index -1 to correctly capture subarrays that start at index 0. For each position, check whether the current prefix sum minus k has been seen before, and if so, measure the length from just after that earliest index up to the current position.

### Dry run for nums = [1, -1, 5, -2, 3], k = 3

| Index j | nums[j] | Prefix sum | Why |
|---|---|---|---|
| seed | - | 0 | Map initialized with prefix sum 0 at index -1, so a subarray starting at index 0 can still be matched. |
| 0 | 1 | 1 | Prefix sum minus k = 1 - 3 = -2 is not in the map, so no match yet; map now also stores 1 at index 0. |
| 1 | -1 | 0 | Prefix sum minus k = 0 - 3 = -3 is not in the map; since 0 is already stored at index -1, that earliest index is kept unchanged. |
| 2 | 5 | 5 | Prefix sum minus k = 5 - 3 = 2 is not in the map, so no match yet; map now also stores 5 at index 2. |
| 3 | -2 | 3 | Prefix sum minus k = 3 - 3 = 0 is in the map at index -1, giving length 3 - (-1) = 4, the new maximum; map now also stores 3 at index 3. |
| 4 | 3 | 6 | Prefix sum minus k = 6 - 3 = 3 is in the map at index 3, giving length 4 - 3 = 1, smaller than the current best of 4. |

**python**

```python
def max_subarray_len(nums, k):
    prefix_sum = 0
    first_seen = {0: -1}
    max_len = 0
    for j, num in enumerate(nums):
        prefix_sum += num
        if (prefix_sum - k) in first_seen:
            max_len = max(max_len, j - first_seen[prefix_sum - k])
        if prefix_sum not in first_seen:
            first_seen[prefix_sum] = j
    return max_len


if __name__ == "__main__":
    nums = [1, -1, 5, -2, 3]
    k = 3
    result = max_subarray_len(nums, k)
    print(result)
```

**java**

```java
import java.util.*;

public class Main {
    public int maxSubArrayLen(int[] nums, int k) {
        Map<Integer, Integer> firstSeen = new HashMap<>();
        firstSeen.put(0, -1);
        int prefixSum = 0;
        int maxLen = 0;
        for (int j = 0; j < nums.length; j++) {
            prefixSum += nums[j];
            if (firstSeen.containsKey(prefixSum - k)) {
                maxLen = Math.max(maxLen, j - firstSeen.get(prefixSum - k));
            }
            if (!firstSeen.containsKey(prefixSum)) {
                firstSeen.put(prefixSum, j);
            }
        }
        return maxLen;
    }

    public static void main(String[] args) {
        int[] nums = {1, -1, 5, -2, 3};
        int k = 3;
        Main solution = new Main();
        System.out.println(solution.maxSubArrayLen(nums, k));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSubArrayLen(vector<int>& nums, int k) {
    unordered_map<int, int> firstSeen;
    firstSeen[0] = -1;
    int prefixSum = 0;
    int maxLen = 0;
    for (int j = 0; j < (int)nums.size(); j++) {
        prefixSum += nums[j];
        if (firstSeen.count(prefixSum - k)) {
            maxLen = max(maxLen, j - firstSeen[prefixSum - k]);
        }
        if (!firstSeen.count(prefixSum)) {
            firstSeen[prefixSum] = j;
        }
    }
    return maxLen;
}

int main() {
    vector<int> nums = {1, -1, 5, -2, 3};
    int k = 3;
    cout << maxSubArrayLen(nums, k) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> Time Complexity: O(n), since each index is processed once with a constant time hash map lookup and insert. Space Complexity: O(n), since the hash map can store up to one entry per distinct prefix sum value.

### Why This Works

This works because every subarray summing to k corresponds to two positions whose prefix sums differ by exactly k, and storing only the earliest index for each prefix sum value guarantees that any match found gives the longest possible subarray ending at the current position, since an earlier start can only make a matching subarray longer, never shorter.

| Case | What Happens |
|---|---|
| Current prefix sum minus k equals a value already in the map | A valid subarray ending at the current index is found; its length is measured from just after the earliest stored index. |
| Current prefix sum minus k is not in the map | No subarray ending at the current index sums to k, so the running maximum length is left unchanged. |
| Current prefix sum has already been seen before | The existing earliest index is kept as is, since overwriting it with a later index could only shorten future matches. |

### Code walkthrough

- A hash map is seeded with prefix sum 0 mapped to index -1 before the loop begins, so subarrays starting at index 0 are handled without a special case.
- At each index, the running prefix sum is updated first, then checked against prefix sum minus k in the map before the current prefix sum is possibly inserted, so the current index is never mistaken for an earlier occurrence of itself.
- The map is only updated when the current prefix sum value is not already present, which is exactly what preserves the earliest index guarantee that maximizes subarray length.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute Force | O(n squared) | O(1) | Recomputes a running sum from every starting index; simple but slow for large n. |
| Prefix Sum + Hash Map | O(n) | O(n) | Single forward pass; trades hash map space for a constant time lookup per index. |

---

## 11. Key Takeaways

The prefix sum plus earliest-index hash map pattern is the standard technique whenever a problem asks for the longest subarray matching a sum condition, and seeding the map with prefix sum 0 at index -1 is what correctly captures subarrays that start from the very beginning of the array.

### Common mistakes

- Overwriting the stored index every time a prefix sum value reappears, instead of keeping only the first index it was ever seen at, which silently shortens the answer.
- Forgetting to seed the map with prefix sum 0 at index -1, which causes subarrays starting at index 0 to be missed entirely.
- Trying to use a sliding window here, which only works when every value in nums is non negative.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| No subarray sums to k | Return 0, since maxLen is never updated away from its initial value. |
| The entire array sums to k | The maximum length equals nums.length, found through a match against the seeded prefix sum 0 at index -1. |
| nums contains only one element, equal to k | The maximum length is 1, found on the very first index checked. |

### Interview tips

- Explicitly explain why a sliding window fails once negative numbers are allowed, before introducing the prefix sum plus hash map approach.
- Point out the seeded entry for prefix sum 0 at index -1 as the detail that makes subarrays starting at index 0 work correctly.
- Contrast this problem with counting subarrays that sum to k, where the map stores counts of occurrences rather than earliest indices.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer emphasizes maximum length rather than count or existence, think prefix sum with a hash map storing the earliest index per value, not the most recent one.

### Interview Follow-up Questions

- How would the solution change if the question asked for the number of subarrays summing to k instead of the longest one?
- Could this be solved without extra space if nums were guaranteed to contain only non negative numbers?
- How would you extend this to find the maximum length subarray whose sum is at most k rather than exactly k?

### Pattern Connections

- Subarray Sum Equals K uses the same prefix sum idea but stores a count of occurrences per prefix sum value instead of the earliest index, since it needs a total count rather than a maximum length.
- Contiguous Array relabels 0s as -1 and reduces to finding the longest subarray summing to 0, the same earliest-index hash map technique used here with k fixed at 0.
- Two Sum is the two element ancestor of this pattern, turning a paired lookup into an O(1) hash map check instead of a nested scan.

> **Complexity Summary**
> 
> The optimized prefix sum plus hash map approach runs in O(n) time and O(n) space, compared to O(n squared) time and O(1) space for the brute force nested scan.

---

## 12. Final Summary

- **Pattern:** Prefix sum combined with a hash map storing the earliest index at which each prefix sum value occurred.
- **Core Idea:** A subarray from index i + 1 to j sums to k exactly when the prefix sum at i equals the prefix sum at j minus k, so the earliest such i gives the longest subarray.
- **Time:** O(n), a single forward pass with constant time hash map operations at each index.
- **Space:** O(n), for storing up to one entry per distinct prefix sum value.
- **Most Important Observation:** Only the earliest index for each prefix sum value should ever be stored, since overwriting it with a later index can only shorten, never lengthen, a future match.
- **Interview Difficulty:** Intermediate, since the prefix sum idea is common but correctly seeding the map and keeping only the earliest index takes real care to get right.
- **One-line memory trick:** Seed with 0 at -1, store the first time you see each running total, and let the gap between indices be the length.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the maximum length of a subarray that sums to k. If there is not one, return 0 instead.

A subarray is a contiguous, non-empty part of the array. Values can be negative, so a longer subarray can have the same sum as a shorter one, and the subarray may start or end anywhere, including the first and last positions. Among all subarrays whose sum is exactly k, return the length of the longest one.

Input format: The first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the maximum length, or 0 if no subarray sums to k.

## Examples

**Example 1**

```
Input:  nums = [1,-1,5,-2,3], k = 3
Output: 4
```

The subarray [1,-1,5,-2] sums to 3 and is the longest.
**Example 2**

```
Input:  nums = [-2,-1,2,1], k = 1
Output: 2
```

The subarray [-1,2] sums to 1 and is the longest.
**Example 3**

```
Input:  nums = [1,2,3], k = 100
Output: 0
```

No subarray sums to 100, so the answer is 0.

## Constraints

- `1 <= nums.length <= 2 * 10^5`
- `-10^4 <= nums[i] <= 10^4`
- `-10^9 <= k <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Think in terms of prefix sums: the sum of a subarray nums[i+1..j] equals prefixSum[j] - prefixSum[i]. You want this difference to equal k.

</details>

<details><summary>Hint 2</summary>

A hash map from prefix-sum value to index lets you check, in O(1), whether some earlier prefix sum equals (current prefix sum - k).

</details>

<details><summary>Hint 3</summary>

To get the maximum length rather than just any valid subarray, store only the earliest index at which each prefix-sum value first occurs - overwriting it with a later index would only shrink the resulting subarray length. Don't forget to seed the map with sum 0 at index -1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long k;
    cin >> n >> k;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the maximum length of a subarray that sums to k.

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
        long k = sc.nextLong();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum length of a subarray that sums to k.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum length of a subarray that sums to k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum length of a subarray that sums to k.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 -1 5 -2 3
```

Expected output:

```
4
```
**Test 2**

Input:

```
4 1
-2 -1 2 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
3 3
1 2 3
```

Expected output:

```
2
```

