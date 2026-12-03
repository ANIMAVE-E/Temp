# Subarray Sum Equals K

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, hash-table, prefix-sum · Category: Arrays

> Brute force to optimized: checking every subarray directly versus a running prefix sum with a hash map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subarray-sum-equals-k  
Code editor: https://algorithmxlr8.io/solve-dsa/subarray-sum-equals-k

## 1. Problem Statement

**Problem Summary:** Given an array nums and an integer k, return the total number of contiguous subarrays whose sum equals k. The array may contain negative numbers.

![](../images/subarray-sum-equals-k/1784798607596-14282284.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Count every contiguous subarray of nums whose sum equals k. |
| Input | nums, an array of integers of size n, possibly including negatives, and k, a target sum. |
| Output | A single integer, the total count of matching subarrays. |
| Constraints | 1 <= nums.length <= 20000, nums[i] and k can be negative, zero, or positive. |
| Requirements | The count includes overlapping subarrays and subarrays of length one; negative numbers rule out a simple sliding window. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Running prefix sum combined with a hash map counting how many times each prefix sum value has occurred. |
| Difficulty | Intermediate |
| Tags | Arrays, Hash Table, Prefix Sum |
| Interview Focus | Recognizing that a subarray sum is a difference of two prefix sums, which turns the search for a matching subarray into a hash map lookup. |

---

## 3. Understand the Problem

Given an array **nums** and an integer **k**, return the total number of contiguous subarrays whose sum equals k. The array may contain negative numbers.

> **Analogy: Counting Every Stretch of a Receipt That Adds to an Exact Total**
> 
> Like scanning a long receipt of charges and refunds for every possible consecutive stretch of lines that adds up to exactly one target amount, where a refund can make an otherwise too large stretch come back down to the target.

![](../images/subarray-sum-equals-k/1784664267480-571041994.png)

*Count every contiguous subarray whose sum equals k*

---

## 4. Understand with Examples

### Example: nums = [1, 1, 1], k = 2

| Subarray | Sum | Why |
|---|---|---|
| [1, 1] (indices 0 and 1) | 2 | the first two elements sum exactly to k |
| [1, 1] (indices 1 and 2) | 2 | the last two elements also sum exactly to k |

### Example: nums = [1, 2, 3], k = 3

| Subarray | Sum | Why |
|---|---|---|
| [1, 2] | 3 | the first two elements sum exactly to k |
| [3] | 3 | the single element 3 already equals k on its own |

### Edge case: nums = [0], k = 0

The single element subarray [0] sums to exactly 0, so with k equal to 0, the answer is **1**.

---

## 5. How Should We Think?

It is worth asking why a sliding window, which works well for similar looking sum problems, does not apply here.

> 💡 **How Should We Think?**
> 
> Observation 1: If every number in nums were guaranteed non negative, growing and shrinking a sliding window would work, since the running sum would only ever move in one direction as the window changes.  
>   
> Observation 2: Because negative numbers are allowed, growing the window does not always increase the sum, so a sliding window cannot reliably decide which direction to move, ruling it out entirely.  
>   
> Observation 3: Two Sum already showed how to turn "does a matching earlier value exist" into an O(1) hash lookup instead of a nested scan. Here, the sum of a subarray from just after index i to index j equals the prefix sum up to j minus the prefix sum up to i, so a subarray summing to k ending at j exists whenever some earlier prefix sum equals the current prefix sum minus k.  
>   
> Observation 4: Storing a running count of how many times each prefix sum value has occurred (not just whether it occurred, since it can repeat) turns that search into a single hash map lookup per position, confirmed by tracing nums equal to [1, 2, 3] with k equal to 3 through to the correct count, 2.

Recognizing a subarray sum as the difference between two prefix sums is what replaces an O(n squared) scan with a single pass hash map lookup, and it is exactly why negative numbers, which break the sliding window, are handled correctly here.

---

## 6. Brute Force Solution

Check every contiguous subarray directly, keeping a running sum as the subarray grows, and count how many of those sums equal k.

### Step by step algorithm

- For every starting index i, start a running sum at 0.
- Extend the subarray one element at a time to every ending index j, adding nums[j] to the running sum.
- Whenever the running sum equals k, increment the count.

**python**

```python
def subarray_sum(nums, k):
    count = 0
    n = len(nums)
    for i in range(n):                                      # every possible starting index
        running_sum = 0
        for j in range(i, n):                                 # extend the subarray one step at a time
            running_sum += nums[j]
            if running_sum == k:
                count += 1
    return count


if __name__ == "__main__":
    nums = [1, 2, 3]
    k = 3
    print(subarray_sum(nums, k))
```

**java**

```java
public class Main {
    int subarraySum(int[] nums, int k) {
        int count = 0;
        int n = nums.length;
        for (int i = 0; i < n; i++) {                             // every possible starting index
            int runningSum = 0;
            for (int j = i; j < n; j++) {                           // extend the subarray one step at a time
                runningSum += nums[j];
                if (runningSum == k) count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        int k = 3;
        Main solution = new Main();
        System.out.println(solution.subarraySum(nums, k));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarraySum(vector<int>& nums, int k) {
    int count = 0;
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                              // every possible starting index
        int runningSum = 0;
        for (int j = i; j < n; j++) {                            // extend the subarray one step at a time
            runningSum += nums[j];
            if (runningSum == k) count++;
        }
    }
    return count;
}

int main() {
    vector<int> nums = {1, 2, 3};
    int k = 3;
    cout << subarraySum(nums, k) << endl;
    return 0;
}
```

### Why the code is written this way

- Every starting index is tried, and for each one the subarray grows one element at a time, so every contiguous subarray is checked exactly once.
- The running sum for a given start is simply extended rather than recomputed from scratch on each extension, keeping the inner loop itself linear.
- This directly handles negative numbers correctly, since every subarray sum is computed explicitly rather than assumed to move in one direction.

---

## 7. Analyze the Brute Force

Every contiguous subarray is directly summed and checked, so every matching subarray is guaranteed to be counted, including when negative numbers are present.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for every pair of start and end indices.  
> **Space:** O(1), only the running sum and count are kept.

**Limitation:** negative numbers rule out a sliding window shortcut (shrinking the window when the sum gets too large does not work if adding more elements could bring the sum back down), and the brute force does not exploit any structure in the cumulative sums to skip ahead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it recomputes and checks every subarray sum independently, even though many subarrays share the exact same starting prefix.  
>   
> What the prefix sum identity fixes directly: any subarray sum from i plus 1 to j equals prefix[j] minus prefix[i], so a subarray ending at j sums to k exactly when prefix[i] equals prefix[j] minus k, for some earlier position i.  
>   
> What Two Sum already proved about this kind of lookup: instead of scanning backward for that matching prefix[i], a hash map turns the search into a single O(1) average lookup.  
>   
> The core idea: keep a running prefix sum, and a hash map counting how many times each prefix sum value has been seen so far, so every position can check for a match in constant time, seeding the map with prefix sum 0 occurring once to correctly count subarrays starting at index 0.

The sum of any subarray from index i plus 1 to j equals the prefix sum up to j minus the prefix sum up to i. So a subarray summing to k exists ending at position j whenever some earlier prefix sum equals the current prefix sum minus k. Keeping a running count of how many times each prefix sum value has occurred lets every position check for a match in constant time.

---

## 9. Optimized Solution

Keep a hash map from prefix sum value to how many times it has occurred, and for each position check how many earlier prefix sums equal the current prefix sum minus k.

### Dry run for nums = [1, 2, 3], k = 3

| Position | Running prefix sum | Looking for (sum minus k) | Matches found | Count so far |
|---|---|---|---|---|
| start | 0 | not applicable | not applicable | 0 (seed: sum 0 occurred once) |
| index 0 (value 1) | 1 | 1 minus 3 = -2 | 0 matches | 0 |
| index 1 (value 2) | 3 | 3 minus 3 = 0 | 1 match (the seeded 0) | 1 |
| index 2 (value 3) | 6 | 6 minus 3 = 3 | 1 match (prefix sum 3 seen once) | 2 |

![](../images/subarray-sum-equals-k/1784664269265-161737018.png)

*Optimized: a running prefix sum with a hash map of how often each sum has occurred*

**python**

```python
def subarray_sum(nums, k):
    count = 0
    prefix_sum = 0
    seen = {0: 1}                                           # an empty prefix (sum 0) has occurred once
    for num in nums:
        prefix_sum += num
        count += seen.get(prefix_sum - k, 0)                    # how many earlier prefixes complete a sum of k
        seen[prefix_sum] = seen.get(prefix_sum, 0) + 1
    return count


if __name__ == "__main__":
    nums = [1, 2, 3]
    k = 3
    print(subarray_sum(nums, k))
```

**java**

```java
import java.util.*;

public class Main {
    int subarraySum(int[] nums, int k) {
        int count = 0;
        int prefixSum = 0;
        Map<Integer, Integer> seen = new HashMap<>();
        seen.put(0, 1);                                            // an empty prefix (sum 0) has occurred once
        for (int num : nums) {
            prefixSum += num;
            count += seen.getOrDefault(prefixSum - k, 0);              // how many earlier prefixes complete a sum of k
            seen.put(prefixSum, seen.getOrDefault(prefixSum, 0) + 1);
        }
        return count;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        int k = 3;
        Main solution = new Main();
        System.out.println(solution.subarraySum(nums, k));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarraySum(vector<int>& nums, int k) {
    int count = 0;
    int prefixSum = 0;
    unordered_map<int, int> seen;
    seen[0] = 1;                                                // an empty prefix (sum 0) has occurred once
    for (int num : nums) {
        prefixSum += num;
        auto it = seen.find(prefixSum - k);
        if (it != seen.end()) count += it->second;                  // how many earlier prefixes complete a sum of k
        seen[prefixSum]++;
    }
    return count;
}

int main() {
    vector<int> nums = {1, 2, 3};
    int k = 3;
    cout << subarraySum(nums, k) << endl;
    return 0;
}
```

### Why This Works

This works because every earlier prefix sum equal to the current prefix sum minus k identifies exactly one valid subarray ending at the current position, so summing up how many times that specific value has already occurred, using the hash map's stored counts, correctly counts every matching subarray without ever re-scanning the array.

| Case | What Happens | Result |
|---|---|---|
| The current prefix sum minus k has been seen before, possibly multiple times | Every one of those earlier occurrences defines a distinct valid subarray ending here | The count increases by however many times that value was previously seen |
| The prefix sum 0 is seeded into the map before the loop starts | A subarray starting at index 0 can be recognized as matching, since it needs a prefix sum of 0 before it | Subarrays starting from the very beginning of the array are correctly counted |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant time average map operations.  
> **Space:** O(n), for the map of prefix sum counts.

---

## 10. Complexity Comparison

| Solution | Time | Space | Handles Negative Numbers | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every subarray directly) | O(n squared) | O(1) | Yes, but slow | Correct, but does not scale to large arrays. |
| Optimized (prefix sum plus hash map) | O(n) | O(n) | Yes, and efficiently | The expected answer, the standard prefix sum counting pattern. |

---

## 11. Key Takeaways

The prefix sum plus hash map pattern used here is the standard technique for "count subarrays matching a sum condition" problems, and the seeded entry for prefix sum 0 is what correctly counts subarrays that start from the very beginning of the array.

### Common Mistakes

- Attempting a sliding window approach, which only works when every number is guaranteed positive. With negative numbers allowed, shrinking or growing the window does not move the sum predictably in one direction.
- Forgetting to seed the map with prefix sum 0 occurring once, which would silently undercount every subarray that starts at index 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to 0 | Subarrays of zeros or of values that cancel each other out both need to be counted correctly. |
| Negative numbers causing the same prefix sum to repeat multiple times | The count in the map correctly accumulates every occurrence. |

### Interview Tips

Explicitly point out why a sliding window will not work here, contrasting it with a similar looking all positive variant of this problem where a sliding window is the right tool.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why not use a sliding window"**, think: negative numbers break the monotonic growth a sliding window depends on.  
> If the interviewer says **"what does the hash map actually store"**, think: how many times each prefix sum value has occurred so far, not just whether it occurred.  
> If the interviewer says **"what if all the numbers were guaranteed positive"**, think: a sliding window would then work, since the running sum could only grow as the window expands.

### Interview Follow-up Questions

- Why does a subarray sum equal the difference of two prefix sums?
- Why must the hash map store a count for each prefix sum instead of just a boolean seen or not seen?
- How would the approach change if all elements of nums were guaranteed to be positive?
- How would you find the longest subarray summing to k instead of counting all of them?
- How would you extend this to count subarrays whose sum is divisible by k rather than exactly equal to it?

### Pattern Connections

- Two Sum, whose hash map complement lookup is the direct ancestor of looking up prefix sum minus k here.
- Product of Array Except Self, whose prefix based precomputation shows the same "build a running value once, reuse it everywhere" instinct applied to products instead of sums.
- Any "count or find a subarray matching a sum condition" problem, especially ones explicitly allowing negative numbers, where prefix sums plus a hash map is the standard first idea to reach for.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** running prefix sum combined with a hash map counting how many times each prefix sum value has occurred.
- **Core Idea:** a subarray sum is the difference of two prefix sums, so counting how many earlier prefixes equal the current prefix sum minus k turns subarray counting into a single hash map lookup per position.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(n) for the optimized approach's hash map.
- **Most Important Observation:** negative numbers make a sliding window unsafe, but they do not affect the prefix sum identity at all, which is why the hash map approach handles them cleanly.
- **Interview Difficulty:** the prefix sum identity itself is a common trick; remembering to seed the map with prefix sum 0 occurring once is the detail most likely to be missed.
- **One line memory trick:** count how many earlier prefixes equal the current prefix minus k.

---

# Practice in the code editor

## Problem

Given an array of integers nums and an integer k, return the total number of subarrays whose sum equals to k.

A subarray is a contiguous non-empty sequence of elements within an array. Two subarrays are different if they start or end at different positions, even when they contain the same values, so every pair of positions (i, j) with i <= j whose elements sum to k is counted once.

The array may contain negative numbers and zeros, so a running window that only grows and shrinks does not work in general. A common approach keeps prefix sums in a hash map and, for each position, counts how many earlier prefix sums equal the current prefix sum minus k.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the number of subarrays whose sum equals k.

## Examples

**Example 1**

```
Input:  nums = [1,1,1], k = 2
Output: 2
```

The subarrays [1,1] at indices 0..1 and [1,1] at indices 1..2 both sum to 2, so the answer is 2.
**Example 2**

```
Input:  nums = [1,2,3], k = 3
Output: 2
```

The subarrays [1,2] and [3] both sum to 3.
**Example 3**

```
Input:  nums = [1,-1,0], k = 0
Output: 3
```

The subarrays [1,-1], [0] and [1,-1,0] all sum to 0.

## Constraints

- `1 <= nums.length <= 2 * 10^4`
- `-1000 <= nums[i] <= 1000`
- `-10^7 <= k <= 10^7`

## Hints

<details><summary>Hint 1</summary>

Checking every possible subarray directly works but revisits the same running totals again and again.

</details>

<details><summary>Hint 2</summary>

Track a running prefix sum as you scan the array once. A subarray from some earlier point to the current point sums to k exactly when the difference between the two prefix sums equals k.

</details>

<details><summary>Hint 3</summary>

Keep a hash map of how many times each prefix sum value has occurred so far. At each position, the number of valid subarrays ending here is however many times (current prefix sum - k) has already been seen.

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
    // Print the total number of contiguous subarrays whose sum equals k.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the total number of contiguous subarrays whose sum equals k.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the total number of contiguous subarrays whose sum equals k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the total number of contiguous subarrays whose sum equals k.

```

## Sample test cases

**Test 1**

Input:

```
3 2
1 1 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
3 3
1 2 3
```

Expected output:

```
2
```

