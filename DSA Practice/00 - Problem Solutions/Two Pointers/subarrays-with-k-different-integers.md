# Subarrays with K Different Integers

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: two-pointers, sliding-window, hash-table · Category: Two Pointers

> Brute force to optimized: recomputing distinct counts versus the atMost(k) minus atMost(k minus 1) sliding window trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subarrays-with-k-different-integers  
Code editor: https://algorithmxlr8.io/solve-dsa/subarrays-with-k-different-integers

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, return the number of contiguous subarrays that contain exactly k different integers.

![](../images/subarrays-with-k-different-integers/1784888133185-953517936.png)

*Exactly k distinct is computed as atMost(k) minus atMost(k-1), each a clean sliding window pass*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and k, an integer |
| Output | The count of contiguous subarrays containing exactly k distinct integers |
| Goal | Count this efficiently, in O(n) time, despite "exactly k" not having an obvious sliding window |
| Constraints | 1 <= nums.length <= 20000, 1 <= nums[i], k <= nums.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Exactly k" distinct values has no clean monotonic sliding-window property | Reframe using an easier, monotonic condition: "at most k" distinct values |
| Growing or shrinking a window changes the distinct count cleanly for "at most" | A standard sliding window works cleanly for "at most k", unlike "exactly k" directly |
| Need exactly k, not at most k | exactly(k) = atMost(k) minus atMost(k-1), a set-subtraction-style identity |

---

## 3. Understand the Problem

Given an integer array **nums** and an integer **k**, return the number of contiguous subarrays that contain exactly k different integers.

> **Analogy: Counting Playlists With Exactly K Distinct Genres**
> 
> Like scanning a long, ordered playlist for every contiguous stretch of songs that contains exactly a certain number of distinct genres, no more and no fewer.

![](../images/subarrays-with-k-different-integers/1784747602395-965259820.png)

*Count every contiguous subarray containing exactly k distinct values*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 1, 2, 3], k = 2

| Step | Result | Why |
|---|---|---|
| Subarrays with exactly 2 distinct values: [1,2], [2,1], [1,2], [2,1,2], [1,2,1,2], [2,3], and the full array (3 distinct) excluded | counting every valid one carefully | Each of these 7 subarrays contains exactly two distinct values, while any subarray reaching the trailing 3 alongside both 1 and 2 contains a third distinct value and is excluded |
| Answer | 7 | 7 total contiguous subarrays have exactly 2 distinct integers |

### Example: nums = [1, 2, 1, 3, 4], k = 3

| Step | Result | Why |
|---|---|---|
| Subarrays with exactly 3 distinct values found by careful counting | a smaller count than the first example | This array's distinct values are spread out differently, yielding fewer windows with exactly 3 distinct integers |
| Answer | 3 | 3 total contiguous subarrays have exactly 3 distinct integers |

### Edge case: k greater than the total number of distinct values in nums

If nums never contains k distinct values in any subarray, including the entire array itself, the answer is **0**.

---

## 5. How Should We Think?

Before forcing a sliding window directly onto "exactly k", notice why that direct attempt struggles: growing a window can increase the distinct count or keep it the same, and shrinking it can decrease it or keep it the same, but neither direction guarantees landing exactly on k in a way that is easy to track incrementally.

> 💡 **Building the Intuition**
> 
> Observation 1: A sliding window works cleanly when a condition is monotonic, meaning growing the window never decreases the measured quantity, and shrinking it never increases it, so there is always one unambiguous direction to move to fix a violation.  
>   
> Observation 2: "At most k distinct values" is exactly such a monotonic condition: growing the window can only add to or maintain the current distinct count, and shrinking it can only remove from or maintain it, giving a clean, always-correct direction to shrink whenever the count exceeds k.  
>   
> Observation 3: "Exactly k distinct values" is not directly monotonic in this way, but it can be built entirely out of two "at most" computations: every subarray counted in atMost(k) either has exactly k distinct values or fewer, and every subarray counted in atMost(k-1) has strictly fewer than k.  
>   
> Observation 4: Subtracting atMost(k-1) from atMost(k) removes precisely the "fewer than k" subarrays from the "at most k" count, leaving behind exactly the subarrays with precisely k distinct values, since both counts are computed over the exact same set of all subarrays.  
>   
> Whenever a problem asks for an "exactly" condition that resists a direct monotonic sliding window, check whether the same condition phrased as "at most", or "at least", is monotonic, and if so, express "exactly k" as the difference of two "at most" computations.

This atMost(k) minus atMost(k-1) identity is a general-purpose trick, not specific to this problem: it converts any "exactly k" counting question into two applications of whatever monotonic sliding window already solves the "at most k" version.

---

## 6. Brute Force Solution

Check every possible subarray directly, counting how many distinct values it contains using a set, and tally those with exactly k distinct values.

### Step by step algorithm

- For every starting and ending position, extract the subarray.
- Count its distinct values using a set.
- If that count equals k, increment the total.

**python**

```python
def subarrays_with_k_distinct(nums, k):
    n = len(nums)
    count = 0
    for i in range(n):
        for j in range(i, n):
            distinct = len(set(nums[i:j + 1]))                    # recomputes distinct values from scratch
            if distinct == k:
                count += 1
    return count


if __name__ == "__main__":
    print(subarrays_with_k_distinct([1, 2, 1, 2, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int subarraysWithKDistinct(int[] nums, int k) {
        int n = nums.length;
        int count = 0;
        for (int i = 0; i < n; i++) {
            for (int j = i; j < n; j++) {
                Set<Integer> distinct = new HashSet<>();
                for (int idx = i; idx <= j; idx++) distinct.add(nums[idx]);   // recomputes distinct values from scratch
                if (distinct.size() == k) count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarraysWithKDistinct(new int[]{1, 2, 1, 2, 3}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarraysWithKDistinct(vector<int>& nums, int k) {
    int n = (int)nums.size();
    int count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            unordered_set<int> distinct;
            for (int idx = i; idx <= j; idx++) distinct.insert(nums[idx]);   // recomputes distinct values from scratch
            if ((int)distinct.size() == k) count++;
        }
    }
    return count;
}

int main() {
    vector<int> nums = {1, 2, 1, 2, 3};
    cout << subarraysWithKDistinct(nums, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- A brand new set is built for every single subarray, since the brute force makes no attempt to reuse any counting work between overlapping subarrays.
- The distinct count is compared to k only after the set for that specific subarray is fully built, since a subarray's true distinct count is only known once every one of its elements has been added to the set.
- The nested loop structure generates every one of the n(n+1)/2 possible contiguous subarrays exactly once, with the outer index as the start and the inner index as the end.

---

## 7. Analyze the Brute Force

Every subarray's true distinct count is directly computed, so every valid one is correctly counted.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) or worse, recomputing the distinct count for every subarray.  
> **Space:** O(n), for the set used per subarray.

**Limitation:** a direct sliding window for "exactly k distinct" is awkward, since neither growing nor shrinking the window changes the distinct count in a simple, one directional way. Recasting the problem in terms of an easier related quantity is the way forward.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's real cost comes from rebuilding a distinct-value set from scratch for every one of the n(n+1)/2 subarrays, throwing away almost all of the counting work done for the previous, heavily-overlapping subarray. A sliding window would fix that reuse problem directly, incrementally adding and removing elements instead of recounting, but only if the target condition is monotonic enough to know unambiguously which direction to shrink or grow in. "Exactly k" fails that test, but "at most k" passes it cleanly, so rather than force a window onto the harder condition, the harder condition is rebuilt out of two applications of the easier one: exactly(k) equals atMost(k) minus atMost(k-1), each of which is a single clean O(n) sliding window pass.

Counting subarrays with "at most k distinct values" is a much easier sliding window problem, since growing the window can only ever increase or keep the distinct count the same, and shrinking it can only decrease or keep it the same, a clean one directional relationship. The number of subarrays with exactly k distinct values is then simply atMost(k) minus atMost(k minus 1), since every subarray with at most k minus 1 distinct values is also counted within at most k, and subtracting removes exactly those, leaving only the ones with exactly k.

---

## 9. Optimized Solution

Implement atMost(k) using a standard sliding window, then compute the exact answer as atMost(k) minus atMost(k minus 1).

### Dry run for nums = [1, 2, 1, 2, 3], k = 2 (computing atMost(2) minus atMost(1))

| Quantity | Meaning | Value | Why |
|---|---|---|---|
| atMost(2) | subarrays with at most 2 distinct values | 12 | This counts every subarray with either 1 or 2 distinct values combined, computed by a single monotonic sliding window pass |
| atMost(1) | subarrays with at most 1 distinct value | 5 | This counts only the subarrays with exactly 1 distinct value, since no subarray here can have 0 distinct values |
| Exactly 2 distinct | atMost(2) minus atMost(1) | 7 | Subtracting removes exactly the 5 subarrays with fewer than 2 distinct values from the 12 with at most 2, leaving only those with precisely 2 |

![](../images/subarrays-with-k-different-integers/1784747604783-266059654.png)

*Optimized: exactly k equals atMost(k) minus atMost(k minus 1), each computed by a sliding window*

**python**

```python
def subarrays_with_k_distinct(nums, k):
    def at_most(k):
        if k == 0:
            return 0
        counts = {}
        left = 0
        result = 0
        for right in range(len(nums)):
            counts[nums[right]] = counts.get(nums[right], 0) + 1
            while len(counts) > k:
                counts[nums[left]] -= 1
                if counts[nums[left]] == 0:
                    del counts[nums[left]]
                left += 1                                              # shrink until at most k distinct remain
            result += right - left + 1                                    # every subarray ending here, starting from left onward
        return result

    return at_most(k) - at_most(k - 1)                                # exactly k distinct values


if __name__ == "__main__":
    print(subarrays_with_k_distinct([1, 2, 1, 2, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int subarraysWithKDistinct(int[] nums, int k) {
        return atMost(nums, k) - atMost(nums, k - 1);                       // exactly k distinct values
    }

    int atMost(int[] nums, int k) {
        if (k == 0) return 0;
        Map<Integer, Integer> counts = new HashMap<>();
        int left = 0, result = 0;
        for (int right = 0; right < nums.length; right++) {
            counts.merge(nums[right], 1, Integer::sum);
            while (counts.size() > k) {
                counts.merge(nums[left], -1, Integer::sum);
                if (counts.get(nums[left]) == 0) counts.remove(nums[left]);
                left++;                                                          // shrink until at most k distinct remain
            }
            result += right - left + 1;                                            // every subarray ending here, starting from left onward
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarraysWithKDistinct(new int[]{1, 2, 1, 2, 3}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int atMost(vector<int>& nums, int k) {
    if (k == 0) return 0;
    unordered_map<int, int> counts;
    int left = 0, result = 0;
    for (int right = 0; right < (int)nums.size(); right++) {
        counts[nums[right]]++;
        while ((int)counts.size() > k) {
            counts[nums[left]]--;
            if (counts[nums[left]] == 0) counts.erase(nums[left]);
            left++;                                                            // shrink until at most k distinct remain
        }
        result += right - left + 1;                                              // every subarray ending here, starting from left onward
    }
    return result;
}

int subarraysWithKDistinct(vector<int>& nums, int k) {
    return atMost(nums, k) - atMost(nums, k - 1);                                 // exactly k distinct values
}

int main() {
    vector<int> nums = {1, 2, 1, 2, 3};
    cout << subarraysWithKDistinct(nums, 2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear sliding window passes.  
> **Space:** O(k), for the frequency map, which never holds more than k plus 1 distinct values at once.

### Why This Works

atMost(k) and atMost(k-1) are both counted over the exact same universe, every contiguous subarray of nums, so atMost(k) is precisely the set of subarrays with distinct count from 1 up to k, and atMost(k-1) is precisely those with distinct count from 1 up to k minus 1. Since the second set is entirely contained within the first, subtracting one count from the other correctly isolates only the subarrays whose distinct count is exactly k, with no overcounting or undercounting, because standard set subtraction between a set and its own subset always yields exactly the remaining elements.

| Quantity | What it counts |
|---|---|
| atMost(k) | Every subarray with distinct count less than or equal to k |
| atMost(k) minus atMost(k-1) | Every subarray with distinct count exactly equal to k, everything in atMost(k) except what atMost(k-1) already covers |

### Code walkthrough

- atMost(k) maintains a frequency map of every value currently inside the window, using its size, the number of distinct keys, as the live distinct-value count for the current window.
- The shrink loop narrows the window strictly from the left until the distinct count drops back to k or below, the one unambiguous direction that always fixes a violation of the monotonic "at most k" condition.
- Adding right minus left plus 1 to the result counts every subarray ending exactly at the current right pointer and starting anywhere from left through right, since all of these subarrays share a distinct-value set that is a subset of the current window and therefore all satisfy "at most k" simultaneously.
- The final answer subtracts atMost(k-1) from atMost(k) directly, needing no further per-subarray inspection once both linear passes are complete.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recompute distinct count per subarray) | O(n squared) or worse | O(n) | Every one of the n(n+1)/2 subarrays rebuilds its own distinct-value set from scratch |
| Optimized (atMost(k) minus atMost(k-1)) | O(n) | O(k) | Two independent linear sliding window passes, each using a frequency map bounded to at most k plus 1 distinct keys at once |

---

## 11. Key Takeaways

The "exactly k equals at most k minus at most k minus 1" reframing is a general trick whenever a direct sliding window for an exact condition is awkward, but the same condition phrased as an inequality, at most, or at least, has a clean, one directional sliding window.

### Common mistakes

- Trying to slide a window directly for the exact condition, which does not have the clean monotonic growing or shrinking property that "at most" does, leading to incorrect or overly complicated window-adjustment logic.
- Forgetting to add right minus left plus 1, every subarray ending at right, starting anywhere from left onward, inside atMost, instead of just checking whether the whole current window itself satisfies the condition once.
- Calling atMost with k minus 1 without a guard for k equal to 0, which would need to correctly return 0 immediately, since no subarray can ever have fewer than 0 distinct values.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equal to 0 | Correctly has no valid subarrays, since every non-empty subarray has at least 1 distinct value, making atMost(0) always 0 |
| k equal to the total number of distinct values in the whole array | Only subarrays containing every distinct value at least once qualify, correctly narrowing to just those via the same atMost(k) minus atMost(k-1) computation |

### Interview tips

- State the "exactly equals at most k minus at most k minus 1" identity explicitly and explain why atMost is the easier building block, since this reframing is the entire insight behind the problem.

> **If The Interviewer Says This, Think This**
> 
> "Count subarrays or substrings with exactly some property" points toward checking whether the same property phrased as "at most" is monotonic and sliding-window-friendly, and if so, computing exactly(k) as atMost(k) minus atMost(k-1).

### Interview Follow-up Questions

- How would you adapt this to count subarrays with at least k distinct values instead of exactly k? The total number of subarrays minus atMost(k-1) directly gives the count with at least k distinct values, reusing the same atMost building block.
- Could this same "exactly equals atMost(k) minus atMost(k-1)" trick apply to other "exactly" conditions, like exactly k odd numbers in a subarray? Yes, as long as the underlying "at most k odd numbers" condition is itself monotonic under window growth and shrinkage, the identical subtraction trick applies directly.
- How would you handle very large k relative to the array's total distinct value count? atMost(k) naturally saturates at counting every possible subarray once k reaches or exceeds the total number of distinct values in nums, so no special-casing is needed beyond what the sliding window already does correctly.

### Pattern Connections

- The canonical example of the "exactly k equals atMost(k) minus atMost(k-1)" identity, useful whenever an exact-count sliding window problem resists a direct monotonic approach.
- Same underlying frequency-map sliding window technique as Longest Substring with At Most K Distinct Characters, just paired here with the subtraction identity to handle an exact count instead of a length optimization.
- Same "reframe a hard exact condition using an easier monotonic one" insight seen broadly whenever a direct approach to a problem fights against the technique being applied, rather than fitting it naturally.

> **Complexity Summary**
> 
> Brute force: O(n squared) or worse time, O(n) space.  
> Optimized (atMost(k) minus atMost(k minus 1)): O(n) time, O(k) space.

---

## 12. Final Summary

- **Pattern:** exactly(k) expressed as atMost(k) minus atMost(k-1), each computed via a monotonic sliding window
- **Core Idea:** "Exactly k distinct" is not itself sliding-window-friendly, but "at most k distinct" is, so the exact count is recovered by subtracting two applications of the easier, monotonic condition
- **Time:** O(n)
- **Space:** O(k), for the frequency map used in each sliding window pass
- **Most Important Observation:** When an "exactly" condition resists a direct sliding window, check whether the same condition as "at most" is monotonic, and express the answer as a difference of two such computations
- **Interview Difficulty:** Hard
- **One-line memory trick:** Exactly k equals at most k minus at most k minus 1, and at most is what actually slides

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the number of good subarrays of nums.

A good array is an array where the number of different integers in that array is exactly k. For example, [1,2,3,1,2] has 3 different integers: 1, 2, and 3.

A subarray is a contiguous part of an array. Subarrays at different positions are counted separately even if they contain the same values. A useful observation is that the number of subarrays with exactly k distinct values equals the number with at most k distinct values minus the number with at most k - 1 distinct values, and both of those can be counted with a sliding window.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the number of subarrays that contain exactly k different integers.

## Examples

**Example 1**

```
Input:  nums = [1,2,1,2,3], k = 2
Output: 7
```

Subarrays formed with exactly 2 different integers: [1,2], [2,1], [1,2], [2,3], [1,2,1], [2,1,2], [1,2,1,2].
**Example 2**

```
Input:  nums = [1,2,1,3,4], k = 3
Output: 3
```

Subarrays formed with exactly 3 different integers: [1,2,1,3], [2,1,3], [1,3,4].

## Constraints

- `1 <= nums.length <= 2 * 10^4`
- `1 <= nums[i], k <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Directly counting subarrays with EXACTLY k distinct values using a sliding window is awkward, since a window's distinct count doesn't shrink monotonically in a way that's easy to control directly.

</details>

<details><summary>Hint 2</summary>

There's a classic trick: 'exactly k' distinct values equals 'at most k' distinct values minus 'at most (k-1)' distinct values. Counting subarrays with AT MOST some number of distinct values IS a straightforward sliding window problem, since you can always shrink the window from the left whenever it has too many distinct values.

</details>

<details><summary>Hint 3</summary>

For a sliding window counting 'at most k distinct', every time the window is valid (at most k distinct values), it contributes (window length) new subarrays, since every subarray ending at the current right pointer and starting anywhere within the current valid window also has at most k distinct values.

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
    // Print the number of contiguous subarrays of nums containing exactly k
    // different integers.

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
        // Print the number of contiguous subarrays of nums containing exactly k
        // different integers.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of contiguous subarrays of nums containing exactly k
    # different integers.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of contiguous subarrays of nums containing exactly k
// different integers.

```

## Sample test cases

**Test 1**

Input:

```
5 2
1 2 1 2 3
```

Expected output:

```
7
```
**Test 2**

Input:

```
5 3
1 2 1 3 4
```

Expected output:

```
3
```

