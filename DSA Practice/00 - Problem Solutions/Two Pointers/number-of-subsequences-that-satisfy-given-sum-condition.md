# Number of Subsequences That Satisfy Given Sum Condition

Difficulty: **Intermediate** · Level 3 · 12 min read · Tags: two-pointers, sorting, combinatorics · Category: Two Pointers

> Brute force to optimized: re-scanning the right index for every left index versus a single shared two-pointer sweep across the sorted array, counting with powers of 2.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-subsequences-that-satisfy-given-sum-condition  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-subsequences-that-satisfy-given-sum-condition

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer target, count the number of non-empty subsequences such that the sum of the minimum and maximum element in that subsequence is less than or equal to target. Return the count modulo 1,000,000,007.

![](../images/number-of-subsequences-that-satisfy-given-sum-condition/1785399520589-978174691.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, target |
| Output | The number of qualifying non-empty subsequences, modulo 1,000,000,007 |
| Goal | Count without enumerating every one of the up to 2 to the n possible subsequences directly |
| Constraints | 1 <= nums.length <= 100000; 1 <= nums[i] <= 1000000; 1 <= target <= 1000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only the min and max of a subsequence matter, not the order or the middle elements | Sorting first, so min and max become the leftmost and rightmost chosen positions |
| Once the min and max are fixed, every element strictly between them is free to include or not | Counting with powers of 2, one factor of 2 per free element |
| The condition, once sorted, only gets easier to satisfy as the max shrinks or the min grows | Two pointers closing inward from both ends |

---

## 3. Understand the Problem

Given nums and target, count how many non-empty subsequences (not necessarily contiguous) have their minimum element plus their maximum element no greater than target, returning the count modulo 1,000,000,007.

> **Analogy: Building Every Valid Team From a Sorted Roster**
> 
> Picture a sorted list of player skill ratings, and needing to count every possible team (any subset) where the weakest player's rating plus the strongest player's rating stays within a budget. Once the weakest and strongest members of a team are fixed, every other player strictly between them in skill can freely join or sit out.

![](../images/number-of-subsequences-that-satisfy-given-sum-condition/1785399522431-594696762.png)

*Fixing the leftmost and rightmost chosen index lets every index between them vary freely*

---

## 4. Understand with Examples

### Example: nums = [3, 5, 6, 7], target = 9

After sorting, [3,5,6,7]: the valid subsequences are [3], [3,5], [3,6], [3,5,6], giving a count of 4.

### Example: nums = [3, 3, 6, 8], target = 10

After sorting, [3,3,6,8]: 6 subsequences satisfy min plus max at most 10.

### Edge case: every pair sums within target

When even the smallest and largest elements combined stay within target, every non-empty subset of the array qualifies, giving 2 to the n minus 1 total subsequences.

---

## 5. How Should We Think?

Before trying to enumerate subsequences directly, notice that sorting the array first turns "minimum and maximum of a subset" into "the leftmost and rightmost chosen index," which is far easier to count over.

> 💡 **Building the Intuition**
> 
> Observation 1: After sorting, if a subsequence's leftmost chosen index is i and rightmost chosen index is j, every index strictly between i and j can independently be included or excluded, contributing a factor of 2 to the power (j minus i) possible subsequences.  
>   
> Observation 2: This indexing scheme, by leftmost and rightmost chosen POSITION rather than by value, counts every subsequence exactly once, even when duplicate values are present.  
>   
> Observation 3: For a fixed left index i, as the right index j decreases, nums[i] + nums[j] only gets smaller, so once a valid j is found, every smaller j (down to i) is also valid, but only the largest valid j is needed since it captures every subsequence for that left index in a single power-of-2 term.  
>   
> Observation 4: As i increases, the largest valid j can only stay the same or decrease, since nums[i] itself is growing, so the search for the right index never needs to move backward.

This leads to counting by leftmost-chosen-index and largest-valid-rightmost-chosen-index, first re-searching per left index, and then, once the right index is seen to only ever move inward, collapsing that search into a single shared sweep.

---

## 6. Brute Force Solution

Sort the array, then for every left index i, scan the right index j downward from the end until nums[i] plus nums[j] fits within target, and add 2 to the power (j minus i) to the running count.

### Step by step algorithm

- Sort nums so the minimum and maximum of any subset become its leftmost and rightmost chosen index.
- Precompute powers of 2 modulo 1,000,000,007 up to n, so 2 to the power (j minus i) is a single array lookup.
- For every left index i, scan j downward from n minus 1 until nums[i] plus nums[j] is at most target (or j drops below i, meaning no valid subsequence starts at i).
- Add 2 to the power (j minus i) to the running total, then move to the next left index.

![](../images/number-of-subsequences-that-satisfy-given-sum-condition/1785399523877-509312376.png)

*Brute force flow: re-scan the right index downward for every left index*

**python**

```python
def num_subseq(nums, target):
    MOD = 1_000_000_007
    nums = sorted(nums)
    n = len(nums)
    pow2 = [1] * n
    for i in range(1, n):
        pow2[i] = (pow2[i - 1] * 2) % MOD

    ans = 0
    for i in range(n):
        j = n - 1
        while j >= i and nums[i] + nums[j] > target:            # re-scan downward for every i
            j -= 1
        if j >= i:
            ans = (ans + pow2[j - i]) % MOD
    return ans
```

**java**

```java
public class Main {
    static int numSubseq(int[] nums, int target) {
        int MOD = 1_000_000_007;
        java.util.Arrays.sort(nums);
        int n = nums.length;
        long[] pow2 = new long[n];
        pow2[0] = 1;
        for (int i = 1; i < n; i++) pow2[i] = (pow2[i - 1] * 2) % MOD;

        long ans = 0;
        for (int i = 0; i < n; i++) {
            int j = n - 1;
            while (j >= i && nums[i] + nums[j] > target) j--;      // re-scan downward for every i
            if (j >= i) ans = (ans + pow2[j - i]) % MOD;
        }
        return (int) ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubseq(vector<int>& nums, int target) {
    const long long MOD = 1000000007;
    sort(nums.begin(), nums.end());
    int n = nums.size();
    vector<long long> pow2(n, 1);
    for (int i = 1; i < n; i++) pow2[i] = (pow2[i - 1] * 2) % MOD;

    long long ans = 0;
    for (int i = 0; i < n; i++) {
        int j = n - 1;
        while (j >= i && nums[i] + nums[j] > target) j--;         // re-scan downward for every i
        if (j >= i) ans = (ans + pow2[j - i]) % MOD;
    }
    return (int)ans;
}
```

### Why the code is written this way

- Sorting up front makes "minimum and maximum of a subset" equivalent to "leftmost and rightmost chosen index," which is what the counting formula relies on.
- Powers of 2 are precomputed once, so the counting step for each left index is an O(1) lookup rather than a repeated multiplication.
- The inner while loop restarts its downward scan from n minus 1 for every single left index, which is the part that makes this version quadratic.

---

## 7. Analyze the Brute Force

### Dry run for nums = [3, 5, 6, 7] (sorted), target = 9

| Left index i | Largest valid right index j | Subsequences counted |
|---|---|---|
| 0 (value 3) | 2 (value 6) | 2^2 = 4 |
| 1 (value 5) | 1 (value 5), since 5+6=11 > 9 | 2^0 = 1 |
| 2 (value 6) | none, 6+6 already exceeds target with itself as both min and max only if duplicated; here j < i | 0 |

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since the right index may be rescanned from near the end for every left index.  
> **Space:** O(n) for the precomputed powers of 2.

**Limitation:** the right index search restarts from scratch for every left index, even though it only ever needs to move inward, never back out, as the left index advances.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why restarting the right-index scan is wasteful: as the left index i increases, nums[i] only grows, so the largest valid right index for a later i can never be larger than it was for an earlier i.  
>   
> What does this monotonic behavior allow: a single shared right pointer that only ever moves inward (decreases), instead of a fresh scan from the end for every left index.  
>   
> How do the two pointers work together: start left at 0 and right at n minus 1; whenever nums[left] + nums[right] is at most target, every subset of the (right minus left) elements strictly between them is valid, so add 2 to that power and advance left; otherwise, the current right is simply too large for any remaining left, so shrink right.  
>   
> The core idea: move both a left and a right pointer inward across the sorted array exactly once, sharing all of the scanning work between every left index instead of repeating it.

With the array sorted, walk a left pointer from the start and a right pointer from the end at the same time. Whenever their sum is at most target, count 2 to the power (right minus left) subsequences and advance left; otherwise, shrink right, since that value is too large to pair validly with the current left, or any left after it.

---

## 9. Optimized Solution

### Dry run for nums = [3, 5, 6, 7] (sorted), target = 9

| left | right | nums[left] + nums[right] | Action |
|---|---|---|---|
| 0 (3) | 3 (7) | 10 > 9 | shrink right to 2 |
| 0 (3) | 2 (6) | 9 <= 9 | add 2^2 = 4; advance left to 1 |
| 1 (5) | 2 (6) | 11 > 9 | shrink right to 1 |
| 1 (5) | 1 (5) | 10 > 9 | shrink right to 0; loop ends since right < left |

![](../images/number-of-subsequences-that-satisfy-given-sum-condition/1785399525396-776026948.png)

*Optimized flow: one shared pass, left and right pointers each move inward only once*

**python**

```python
def num_subseq(nums, target):
    MOD = 1_000_000_007
    nums = sorted(nums)
    n = len(nums)
    pow2 = [1] * n
    for i in range(1, n):
        pow2[i] = (pow2[i - 1] * 2) % MOD

    left, right = 0, n - 1
    ans = 0
    while left <= right:
        if nums[left] + nums[right] <= target:
            ans = (ans + pow2[right - left]) % MOD    # every index strictly between is free to include
            left += 1
        else:
            right -= 1                                  # too large to pair with this left, or any left after it
    return ans
```

**java**

```java
public class Main {
    static int numSubseq(int[] nums, int target) {
        int MOD = 1_000_000_007;
        java.util.Arrays.sort(nums);
        int n = nums.length;
        long[] pow2 = new long[n];
        pow2[0] = 1;
        for (int i = 1; i < n; i++) pow2[i] = (pow2[i - 1] * 2) % MOD;

        int left = 0, right = n - 1;
        long ans = 0;
        while (left <= right) {
            if (nums[left] + nums[right] <= target) {
                ans = (ans + pow2[right - left]) % MOD;   // every index strictly between is free to include
                left++;
            } else {
                right--;                                    // too large to pair with this left, or any left after it
            }
        }
        return (int) ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSubseq(vector<int>& nums, int target) {
    const long long MOD = 1000000007;
    sort(nums.begin(), nums.end());
    int n = nums.size();
    vector<long long> pow2(n, 1);
    for (int i = 1; i < n; i++) pow2[i] = (pow2[i - 1] * 2) % MOD;

    int left = 0, right = n - 1;
    long long ans = 0;
    while (left <= right) {
        if (nums[left] + nums[right] <= target) {
            ans = (ans + pow2[right - left]) % MOD;        // every index strictly between is free to include
            left++;
        } else {
            right--;                                          // too large to pair with this left, or any left after it
        }
    }
    return (int)ans;
}
```

### Why This Works

Each iteration either advances left or shrinks right, so the two pointers together make at most n total moves across the entire array, instead of n separate scans of up to n steps each. Every subsequence is still counted exactly once, by its leftmost and rightmost chosen index, since that indexing never changes, only the way it is searched for becomes a single shared sweep.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the initial sort; the two-pointer sweep itself is O(n).  
> **Space:** O(n) for the precomputed powers of 2 (O(1) extra beyond the sort and that array).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-scan right index per left index) | O(n squared) worst case | O(n) for powers of 2 | Correct, but repeats scanning work that never needs to be redone. |
| Optimized (two pointers, one shared sweep) | O(n log n), dominated by sorting | O(n) for powers of 2 | The expected answer; the two-pointer sweep itself is linear. |

---

## 11. Key Takeaways

The key realization is that after sorting, a subsequence is fully characterized by its leftmost and rightmost chosen index, everything strictly between is free, which turns subset counting into a two-pointer sweep with powers of 2.

### Common Mistakes

- Forgetting to sort first, without which "minimum and maximum" cannot be read directly off index positions.
- Double counting subsequences by trying to count based on value instead of index when duplicates are present.
- Advancing both pointers on a valid pair instead of only the left pointer, which would skip valid subsequences that share the same left index with a smaller right index.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element array | Qualifies if twice that element is at most target (min and max are the same element). |
| Every element pairs successfully with every other | Every non-empty subset qualifies, 2 to the n minus 1 total. |

### Interview Tips

Explaining upfront why sorting turns "minimum and maximum of a subset" into "leftmost and rightmost index," and why that avoids double-counting duplicates, shows the counting insight has been fully understood before any pointer code is written.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you count subsets without listing them"**, think: fix the leftmost and rightmost chosen index, and every index between is a free binary choice.  
> If the interviewer says **"how do duplicates affect this"**, think: count by index position after sorting, not by value, and duplicates are handled automatically.

### Interview Follow-up Questions

- How would the counting formula change if the condition were on the sum of all elements instead of just the minimum and maximum?
- Why is sorting by index position, rather than counting distinct values, the detail that avoids double-counting duplicates?
- Can you adapt this two-pointer counting technique to count subsequences whose max minus min is within a limit, instead of max plus min?

### Pattern Connections

- Two Pointers problems in general, where a monotonic relationship between a sorted array's ends lets one shared inward sweep replace repeated re-scanning.
- Combinatorial counting problems that use powers of 2 to represent "every subset of a fixed group of free elements."

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time in the worst case; the optimized two-pointer sweep runs in O(n log n) time, dominated entirely by the initial sort. Both use O(n) space for the precomputed powers of 2.

---

## 12. Final Summary

- **Pattern:** sort, then count subsequences by their leftmost and rightmost chosen index using a two-pointer sweep and powers of 2.
- **Core Idea:** after sorting, every subsequence is uniquely identified by its leftmost and rightmost chosen index, and every index strictly between contributes a free factor of 2.
- **Time:** O(n squared) worst case for the brute force, O(n log n) for the optimized two-pointer sweep.
- **Space:** O(n) for the precomputed powers of 2 in both versions.
- **Most Important Observation:** as the left index advances, the largest valid right index only ever moves inward, letting one shared sweep replace a fresh scan per left index.
- **Interview Difficulty:** the two-pointer mechanics are simple once sorted; recognizing the leftmost/rightmost-index counting trick is the real insight.
- **One line memory trick:** sort, then count by leftmost and rightmost chosen position, powers of 2 for everything in between.

---

# Practice in the code editor

## Problem

You are given an array of integers nums and an integer target.

Return the number of non-empty subsequences of nums such that the sum of the minimum and maximum element on it is less or equal to target. Since the answer may be too large, return it modulo 10^9 + 7.

A subsequence is formed by choosing any non-empty set of positions of nums. Subsequences are told apart by the positions they use, not by their values, so two equal values at different positions give two different subsequences. A subsequence with a single element x has minimum and maximum both equal to x, so it counts when 2 * x <= target. Only the minimum and the maximum matter, so the order of the elements does not affect the answer.

Input format: The first line contains two integers n and target, where n is the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print a single integer, the number of valid subsequences modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  nums = [3,5,6,7], target = 9
Output: 4
```

There are 4 subsequences that satisfy the condition. [3]: 3 + 3 <= 9. [3,5]: 3 + 5 <= 9. [3,5,6]: 3 + 6 <= 9. [3,6]: 3 + 6 <= 9.
**Example 2**

```
Input:  nums = [3,3,6,8], target = 10
Output: 6
```

There are 6 subsequences that satisfy the condition (nums can have repeated numbers): [3], [3], [3,3], [3,6], [3,6], [3,3,6].
**Example 3**

```
Input:  nums = [2,3,3,4,6,7], target = 12
Output: 61
```

There are 63 non-empty subsequences, and two of them do not satisfy the condition: [6,7] (6 + 7 = 13) and [7] (7 + 7 = 14). Number of valid subsequences = 63 - 2 = 61.

## Constraints

- `1 <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^6`
- `1 <= target <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort the array first, so a subsequence's minimum and maximum become its leftmost and rightmost chosen index.

</details>

<details><summary>Hint 2</summary>

For a fixed leftmost index, every index strictly between it and the largest valid rightmost index is free to include or not, contributing a power of 2.

</details>

<details><summary>Hint 3</summary>

Walk a left pointer forward and a right pointer backward together across the sorted array in a single shared sweep.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, target;
    cin >> n >> target;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the number of qualifying non-empty subsequences, modulo 1000000007.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), target = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the number of qualifying non-empty subsequences, modulo 1000000007.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of qualifying non-empty subsequences, modulo 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of qualifying non-empty subsequences, modulo 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
4 9
3 5 6 7
```

Expected output:

```
4
```
**Test 2**

Input:

```
4 10
3 3 6 8
```

Expected output:

```
6
```

