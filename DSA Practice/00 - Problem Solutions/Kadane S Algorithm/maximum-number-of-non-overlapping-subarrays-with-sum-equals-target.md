# Maximum Number of Non-Overlapping Subarrays With Sum Equals Target

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: backtracking over every combination of matches versus a greedy prefix-sum scan that takes the earliest match and resets.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-non-overlapping-subarrays-with-sum-equals-target  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-non-overlapping-subarrays-with-sum-equals-target

## 1. Problem Statement

Given an integer array **nums** and an integer **target**, return the maximum number of non-empty, non-overlapping subarrays whose sum equals exactly target.

![](../images/maximum-number-of-non-overlapping-subarrays-with-sum-equals-target/1785012205561-549271872.png)

*Track prefix sums in a hash set; greedily cut the moment a valid subarray completes, then reset*

| Aspect | Detail |
|---|---|
| Input | An integer array nums, and an integer target |
| Output | The maximum count of non-overlapping subarrays that can be chosen, each summing exactly to target |
| Goal | Find this in a single linear pass, without checking every possible combination of matching subarrays |
| Constraints | 1 <= nums.length <= 10^5; -10^4 <= nums[i] <= 10^4; 0 <= target <= 10^6 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the MAXIMUM COUNT of non-overlapping matches, not their positions or lengths | A greedy strategy: always take the earliest-ending valid subarray found, since it leaves the most room for future matches |
| Detecting a subarray summing to target ending at any position | A running prefix sum, checked against a hash set of previously seen prefix sums (prefixSum - target) |
| Once a subarray is taken, nothing before it can ever be reused | Reset the prefix sum and the seen-set completely after every successful cut, rather than tracking sums across the whole array |

---

## 3. Understand the Problem

Given nums and target, greedily choose as many non-overlapping subarrays as possible, each summing exactly to target, maximizing the total count chosen.

> **Analogy: Cutting the Shortest Possible Ribbon Segments to Maximize Count**
> 
> Like cutting a long ribbon into as many non-overlapping segments as possible, where each segment must have a specific target "weight". Always making the very next cut as soon as a valid segment is found (rather than waiting to see if a longer segment starting from the same point might also work) never hurts, and always leaves the maximum possible ribbon remaining for further segments.

![](../images/maximum-number-of-non-overlapping-subarrays-with-sum-equals-target/1785012207324-61606611.png)

*Taking the earliest-ending match and resetting completely maximizes room for future matches*

---

## 4. Understand with Examples

### Example: nums = [1,1,1,1,1], target = 2

| Step | Result | Why |
|---|---|---|
| The subarray [1,1] (indices 0-1) sums to 2. Cut here, reset, and continue from index 2 | First match found | Taking this subarray as early as possible maximizes room for a second one |
| The subarray [1,1] (indices 2-3) sums to 2. Cut here again | Second match found | Index 4 remains unused, but no further target-summing subarray exists starting there alone |
| Answer | 2 | Two non-overlapping subarrays, each summing to 2, is the maximum achievable |

### Example: nums = [-1,3,5,1,4,2,-9], target = 6

| Step | Result | Why |
|---|---|---|
| The subarray [1,4,2] (indices 3-5) is one valid match; separately [-1,3,5,1,4,2,-9] as a whole doesn't need considering since a shorter internal match exists | 2 non-overlapping matches found total | Greedily cutting as early as possible finds 2 non-overlapping target-summing subarrays |
| Answer | 2 | This is the maximum achievable count of non-overlapping matches |

---

## 5. How Should We Think?

Before trying every possible combination of matching subarrays to find the best non-overlapping set, notice that greedily taking the EARLIEST-ending match, then resetting completely, is always at least as good as any alternative strategy.

> 💡 **Building the Intuition**
> 
> Observation 1: A subarray summing to target can be detected using a running prefix sum: if (currentPrefixSum - target) was seen at some earlier position, the subarray between that earlier position and now sums to exactly target.  
>   
> Observation 2: Among all subarrays ending at any given position that could complete a match, taking the one that ends AS SOON AS POSSIBLE (the greedy choice) never leaves fewer future opportunities than taking a later-ending one would, since ending earlier only ever frees up more room afterward.  
>   
> Observation 3: Once a match is taken, nothing before that cut point can ever be reused in a future (non-overlapping) match, so the prefix sum and the set of previously seen prefix sums can be reset completely, starting fresh as if a brand new array began right after the cut.  
>   
> Observation 4: Repeating this greedy "detect, take, reset" cycle across the whole array in one linear pass finds the maximum possible count of non-overlapping matches.  
>   
> Recognizing that greedily taking the earliest valid match is provably optimal (a classic exchange-argument style greedy, similar to interval scheduling) avoids needing to consider every possible combination of matches.

This is a greedy strategy built on prefix-sum hashing (as used for detecting target-sum subarrays generally), where the key insight is that taking the earliest match and resetting completely is always optimal.

---

## 6. Brute Force Solution

Find every subarray summing to target directly, then use backtracking to choose the maximum non-overlapping subset among them.

### Step by step algorithm

- For every possible starting index, walk forward, recording every (start, end) pair whose sum equals target.
- Use backtracking over the recorded matches: for each match, either skip it entirely, or take it (if it doesn't overlap the most recently chosen match) and recurse, tracking the maximum count achievable.

**python**

```python
def max_non_overlapping(nums, target):
    n = len(nums)
    matches = []
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]                                             # extend the subarray by one and recompute its sum directly
            if total == target:
                matches.append((start, end))

    def backtrack(idx, last_end):
        if idx == len(matches):
            return 0
        skip = backtrack(idx + 1, last_end)                                # option 1: don't use this match at all
        take = 0
        if matches[idx][0] > last_end:                                     # option 2: use this match, if it doesn't overlap the previous choice
            take = 1 + backtrack(idx + 1, matches[idx][1])
        return max(skip, take)

    return backtrack(0, -1)


if __name__ == "__main__":
    print(max_non_overlapping([1, 1, 1, 1, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int maxNonOverlapping(int[] nums, int target) {
        int n = nums.length;
        List<int[]> matches = new ArrayList<>();
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int end = start; end < n; end++) {
                total += nums[end];                                              // extend the subarray by one and recompute its sum directly
                if (total == target) matches.add(new int[]{start, end});
            }
        }
        return backtrack(matches, 0, -1);
    }

    int backtrack(List<int[]> matches, int idx, int lastEnd) {
        if (idx == matches.size()) return 0;
        int skip = backtrack(matches, idx + 1, lastEnd);                          // option 1: don't use this match at all
        int take = 0;
        if (matches.get(idx)[0] > lastEnd) {                                       // option 2: use this match, if it doesn't overlap the previous choice
            take = 1 + backtrack(matches, idx + 1, matches.get(idx)[1]);
        }
        return Math.max(skip, take);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxNonOverlapping(new int[]{1, 1, 1, 1, 1}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int backtrack(vector<pair<int,int>>& matches, int idx, int lastEnd) {
    if (idx == (int)matches.size()) return 0;
    int skip = backtrack(matches, idx + 1, lastEnd);                            // option 1: don't use this match at all
    int take = 0;
    if (matches[idx].first > lastEnd) {                                          // option 2: use this match, if it doesn't overlap the previous choice
        take = 1 + backtrack(matches, idx + 1, matches[idx].second);
    }
    return max(skip, take);
}

int maxNonOverlapping(vector<int>& nums, int target) {
    int n = (int)nums.size();
    vector<pair<int,int>> matches;
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int end = start; end < n; end++) {
            total += nums[end];                                                  // extend the subarray by one and recompute its sum directly
            if (total == target) matches.push_back({start, end});
        }
    }
    return backtrack(matches, 0, -1);
}

int main() {
    vector<int> nums = {1, 1, 1, 1, 1};
    cout << maxNonOverlapping(nums, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- Every matching subarray is found first, in a single O(n squared) pass, since the backtracking step needs the full list of candidates.
- The backtracking explores both "skip this match" and "take this match" at every step, correctly considering every possible non-overlapping subset.
- lastEnd tracks the most recently chosen match's ending position, ensuring only genuinely non-overlapping matches can be taken together.

---

## 7. Analyze the Brute Force

Every possible combination of non-overlapping matches is considered via backtracking, so the correct maximum count is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) to find every match, plus O(2^k) in the worst case for the backtracking over k matches.  
> **Space:** O(k) for the recursion stack and stored matches.

**Limitation:** exploring every possible subset of matches via backtracking ignores that a simple greedy rule (always take the earliest-ending match, then reset) is provably optimal, avoiding the exponential search entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force explores every possible subset of matches via backtracking. Instead, greedily scan left to right with a running prefix sum and a hash set of prefix sums seen since the last cut. The moment (currentPrefixSum - target) is found in the seen set, a match completes at the earliest possible point; take it immediately, increment the count, and completely reset both the prefix sum and the seen set (since nothing before this point can ever be reused), then continue scanning from the very next position.

Maintain a hash set seen (initialized to {0}) and a running prefix sum. For each element, add it to the prefix sum, then check whether (prefix - target) is in seen. If so, increment the count and reset both prefix and seen entirely. Otherwise, add the current prefix sum to seen and continue.

---

## 9. Optimized Solution

Greedily scan with a running prefix sum and a hash set, taking the earliest match and resetting completely each time.

### Dry run for nums = [1,1,1,1,1], target = 2

| x | prefix | prefix - target | In seen? | Action | count |
|---|---|---|---|---|---|
| 1 | 1 | -1 | No | Add prefix=1 to seen: {0, 1} | 0 |
| 1 | 2 | 0 | Yes (0 is in seen) | Match found! count++, reset seen={0}, prefix=0 | 1 |
| 1 | 1 | -1 | No | Add prefix=1 to seen: {0, 1} | 1 |
| 1 | 2 | 0 | Yes (0 is in seen) | Match found! count++, reset seen={0}, prefix=0 | 2 |
| 1 | 1 | -1 | No | Add prefix=1 to seen: {0, 1} | 2 |

> **Final answer**
> 
> Two matches were found and taken, giving a final count of 2, matching the expected answer.

**python**

```python
def max_non_overlapping(nums, target):
    seen = {0}                                                              # prefix sums seen SINCE the last cut (0 represents "no elements yet")
    prefix = 0
    count = 0
    for x in nums:
        prefix += x
        if prefix - target in seen:                                        # a subarray summing to target ends exactly here
            count += 1                                                     # greedily take it immediately, the earliest possible ending point
            seen = {0}                                                     # reset tracking completely; nothing before this point can be reused
            prefix = 0
        else:
            seen.add(prefix)
    return count


if __name__ == "__main__":
    print(max_non_overlapping([1, 1, 1, 1, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int maxNonOverlapping(int[] nums, int target) {
        Set<Integer> seen = new HashSet<>();
        seen.add(0);                                                              // prefix sums seen SINCE the last cut (0 represents "no elements yet")
        int prefix = 0;
        int count = 0;
        for (int x : nums) {
            prefix += x;
            if (seen.contains(prefix - target)) {                                   // a subarray summing to target ends exactly here
                count++;                                                             // greedily take it immediately, the earliest possible ending point
                seen = new HashSet<>();                                              // reset tracking completely; nothing before this point can be reused
                seen.add(0);
                prefix = 0;
            } else {
                seen.add(prefix);
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxNonOverlapping(new int[]{1, 1, 1, 1, 1}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxNonOverlapping(vector<int>& nums, int target) {
    unordered_set<int> seen;
    seen.insert(0);                                                              // prefix sums seen SINCE the last cut (0 represents "no elements yet")
    int prefix = 0;
    int count = 0;
    for (int x : nums) {
        prefix += x;
        if (seen.count(prefix - target)) {                                         // a subarray summing to target ends exactly here
            count++;                                                                // greedily take it immediately, the earliest possible ending point
            seen.clear();                                                            // reset tracking completely; nothing before this point can be reused
            seen.insert(0);
            prefix = 0;
        } else {
            seen.insert(prefix);
        }
    }
    return count;
}

int main() {
    vector<int> nums = {1, 1, 1, 1, 1};
    cout << maxNonOverlapping(nums, 2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass, since each element is processed exactly once regardless of how many resets occur.  
> **Space:** O(n) in the worst case for the seen set (though it resets to size 1 after every successful match).

### Why This Works

Whenever a valid target-summing subarray completes, taking it at the EARLIEST possible ending point can never be worse than waiting for a later-ending match starting from the same or an earlier position, since ending earlier only ever leaves MORE of the array available for subsequent matches, never less. This greedy exchange argument guarantees that always taking the first detected match, then resetting completely (since nothing before the cut can be reused), accumulates the true maximum count.

| Case | What happens |
|---|---|
| prefix - target is found in seen | A valid match completes here; take it immediately, increment count, and reset prefix and seen entirely |
| prefix - target is not in seen | No match completes yet; add the current prefix to seen and continue scanning |

### Code walkthrough

- seen is initialized to {0}, representing the "empty prefix" (a subarray starting from the very beginning of the current segment).
- The reset (seen = {0}, prefix = 0) happens immediately upon a successful match, discarding all prior prefix-sum history, since none of it can ever be reused after this cut.
- count is incremented exactly once per successful greedy match, directly representing the final answer.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (find every match, backtrack over subsets) | O(n squared) + O(2^k) | O(k) | Every possible combination of non-overlapping matches is explored via backtracking |
| Optimized (greedy prefix-sum scan with reset) | O(n) | O(n) | A single linear pass, greedily taking and resetting on every match found |

---

## 11. Key Takeaways

The greedy strategy of "always take the earliest-ending match, then reset completely" is provably optimal here (a classic interval-scheduling-style exchange argument), turning what looks like a combinatorial optimization problem into a single linear greedy pass.

### Common mistakes

- Trying to find the LONGEST or otherwise "best" match at each opportunity instead of the EARLIEST one, which is unnecessary and can be slower without improving correctness.
- Forgetting to reset the prefix sum and seen set completely after a successful match, which would incorrectly allow a "match" to reuse elements from before the cut.
- Not proving (or at least recognizing) why the greedy choice is optimal, which risks applying greedy reasoning incorrectly to a problem where it might not actually hold.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| No subarray anywhere sums to target | The answer is 0 |
| target = 0 and nums contains zeros | Every individual zero (and any subarray summing to exactly 0) can count as a separate match |
| The entire array sums to target, but only as one single subarray | The answer is 1, since no smaller non-overlapping pieces also happen to sum to target |

### Interview tips

- Explicitly justify the greedy choice ("taking the earliest match never leaves fewer opportunities than any alternative") before coding, since interviewers specifically want to see that the greedy strategy's correctness has been reasoned through, not just assumed.

> **If The Interviewer Says This, Think This**
> 
> "Maximum COUNT of non-overlapping subarrays/intervals matching a condition" points toward a greedy strategy: take the earliest-ending valid option found, then continue searching from just after it, discarding all prior state.

### Interview Follow-up Questions

- How would you prove the greedy strategy is optimal? Via an exchange argument: any optimal solution's first chosen match can be replaced with the earliest-ending match without decreasing the total count, since the earliest match ends at or before the optimal solution's first match, leaving at least as much room for the rest.
- How would you also report the actual chosen subarrays, not just the count? Track the (start, end) indices of each greedy match as it's found, appending to a result list instead of just incrementing a counter.
- What if you wanted the maximum TOTAL LENGTH covered by non-overlapping matches, not the maximum count? This changes the objective entirely, and the simple "earliest match" greedy may no longer be optimal; a DP-based approach would likely be needed instead.

### Pattern Connections

- Combines prefix-sum hashing (for detecting target-sum subarrays, as in Subarray Sum Equals K) with a greedy "earliest valid choice, then reset" strategy, structurally similar to classic interval scheduling's "earliest finish time" greedy rule.

> **Complexity Summary**
> 
> Brute force: O(n squared) + O(2^k) time, O(k) space.  
> Optimized (greedy prefix-sum scan with reset): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Greedy scan using prefix-sum hashing, taking the earliest valid match and resetting completely each time
- **Core Idea:** Taking the earliest-ending target-summing subarray, then discarding all prior state, is always at least as good as any alternative strategy
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Ending a match as early as possible only ever leaves MORE room for future matches, making the greedy choice provably optimal
- **Interview Difficulty:** Hard
- **One-line memory trick:** On finding prefix - target in seen, count++ and reset seen/prefix completely

---

# Practice in the code editor

## Problem

Given an array nums and an integer target, return the maximum number of non-empty non-overlapping subarrays such that the sum of values in every such subarray is equal to target.

A subarray is a contiguous, non-empty part of the array. Two subarrays are non-overlapping when they share no index. The chosen subarrays do not have to cover the whole array, and elements between them can be left unused. Values can be negative, so a subarray with sum target can contain negative numbers. If no subarray sums to target, the answer is 0.

Input format: The first line contains two integers n and target. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the maximum number of non-overlapping subarrays with sum equal to target.

## Examples

**Example 1**

```
Input:  nums = [1,1,1,1,1], target = 2
Output: 2
```

There are 2 non-overlapping subarrays [1,1,1,1,1] with sum equals to target (2): indices 0 to 1 and indices 2 to 3.
**Example 2**

```
Input:  nums = [-1,3,5,1,4,2,-9], target = 6
Output: 2
```

There are 3 subarrays with sum equal to 6: [5,1], [4,2] and [3,5,1,4,2,-9], but only the first 2 are non-overlapping.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`
- `0 <= target <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Track a running prefix sum and a hash set of prefix sums seen since the last cut (starting with {0}).

</details>

<details><summary>Hint 2</summary>

A subarray summing to target completes the moment (currentPrefix - target) is found in the seen set.

</details>

<details><summary>Hint 3</summary>

Greedily take the match as soon as it's found (the earliest possible ending point), then reset both the prefix sum and the seen set completely, since nothing before the cut can be reused.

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
    // Print the maximum number of non-overlapping subarrays whose sum
    // equals exactly target.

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
        int target = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum number of non-overlapping subarrays whose sum
        // equals exactly target.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum number of non-overlapping subarrays whose sum
    # equals exactly target.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum number of non-overlapping subarrays whose sum
// equals exactly target.

```

## Sample test cases

**Test 1**

Input:

```
5 2
1 1 1 1 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
7 6
-1 3 5 1 4 2 -9
```

Expected output:

```
2
```

