# Find Two Non-overlapping Sub-arrays Each With Target Sum

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: comparing every pair of matches directly versus a sliding window combined with a running best-match-so-far array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-two-non-overlapping-sub-arrays-each-with-target-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/find-two-non-overlapping-sub-arrays-each-with-target-sum

## 1. Problem Statement

Given an array of positive integers **arr** and an integer **target**, find two non-overlapping (no shared indices) contiguous subarrays, each summing exactly to target, minimizing the sum of their two lengths. Return this minimum sum of lengths, or -1 if no such pair of subarrays exists.

![](../images/find-two-non-overlapping-sub-arrays-each-with-target-sum/1785011164885-777728315.png)

*Slide for target-sum matches; track the best length seen so far before each position*

| Aspect | Detail |
|---|---|
| Input | An array of positive integers arr, and an integer target |
| Output | The minimum sum of lengths of two non-overlapping subarrays each summing to target, or -1 if no such pair exists |
| Goal | Find this without checking every possible pair of matching subarrays directly |
| Constraints | 1 <= arr.length <= 10^5; 1 <= arr[i], target <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| All array values are POSITIVE, and looking for subarrays summing to an exact target | A variable-size sliding window finds every such matching subarray in one linear pass |
| Need TWO non-overlapping matches, minimizing their combined length | Track the best (shortest) match found "so far" as a running value, so any new match found further right can instantly combine with the best earlier, non-overlapping match |
| A later match must not overlap an earlier one | Track the best match ending at OR BEFORE each index, so looking up "the best match to the left of my current window's start" is an O(1) lookup |

---

## 3. Understand the Problem

Given a positive-integer array arr and a target sum, find two non-overlapping contiguous subarrays that both sum exactly to target, minimizing the total combined length of the two, or determine that no such pair exists.

> **Analogy: Splitting a Grocery Bill Into Two Separate Receipts**
> 
> Like scanning a long grocery receipt looking for two separate, non-overlapping runs of items that each add up to exactly a target amount, and wanting the two shortest such runs combined. As each qualifying run is found while scanning left to right, remembering the shortest run seen so far (up to just before where the newest run begins) lets a fresh combination be checked instantly, without ever re-scanning earlier parts of the receipt.

![](../images/find-two-non-overlapping-sub-arrays-each-with-target-sum/1785011166686-360572005.png)

*Every new target-sum match instantly combines with the best non-overlapping match found so far*

---

## 4. Understand with Examples

### Example: arr = [3,2,2,4,3], target = 3

| Step | Result | Why |
|---|---|---|
| The subarray [3] at index 0 sums to target (length 1). The subarray [3] at index 4 also sums to target (length 1) | Two non-overlapping matches, lengths 1 and 1 | These two subarrays share no indices at all |
| Answer | 2 | 1 + 1 = 2, the minimum combined length achievable |

### Example: arr = [7,3,4,7], target = 7

| Step | Result | Why |
|---|---|---|
| The subarray [7] at index 0 sums to target (length 1). The subarray [7] at index 3 also sums to target (length 1) | Two non-overlapping matches, lengths 1 and 1 | These two subarrays share no indices at all |
| Answer | 2 | 1 + 1 = 2, the minimum combined length achievable |

### Edge case: no two non-overlapping matches exist

If fewer than two non-overlapping subarrays summing to target can be found anywhere in arr (even if one or more individual matches exist), the answer is -1.

---

## 5. How Should We Think?

Before checking every possible pair of matching subarrays against each other, notice that once matches are found scanning left to right, only the SHORTEST match seen so far ever needs remembering.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every value in arr is positive, a sliding window's sum only ever grows as it grows and shrinks as it shrinks, so a standard variable-size sliding window (grow, then shrink while sum exceeds target) finds every subarray summing exactly to target in a single linear pass.  
>   
> Observation 2: When a match [left, right] is found, any earlier match that ends before left (non-overlapping) could combine with it; among all such earlier matches, only the SHORTEST one ever matters, since a shorter combined length is always at least as good.  
>   
> Observation 3: Maintaining a running array bestEndingAtOrBefore[i], holding the shortest match found anywhere from the very start up through index i, lets "the best non-overlapping match to my left" be looked up in O(1) the moment a new match is found.  
>   
> Observation 4: Every time a new match [left, right] completes, check bestEndingAtOrBefore[left - 1] (if it exists) and combine it with the new match's length, updating the overall answer; then update bestEndingAtOrBefore[right] with the running best.  
>   
> Recognizing that only a single running "best-so-far" value (not every individual earlier match) is ever needed to check for a valid combination collapses an apparently quadratic pairing search into one linear pass.

This is a variable-size sliding window (for finding target-sum matches) paired with a running "best value seen so far" array (mirroring Kadane's running-value philosophy), enabling instant combination checks as new matches are discovered.

---

## 6. Brute Force Solution

First find every subarray summing to target directly, then check every pair of matches for non-overlap, tracking the minimum combined length.

### Step by step algorithm

- For every possible starting index, walk forward, recording every (start, end) pair whose sum equals target.
- For every pair of recorded matches, check whether they overlap; if not, track the minimum combined length among all non-overlapping pairs.

**python**

```python
def min_sum_of_lengths(arr, target):
    n = len(arr)
    matches = []
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += arr[end]                                              # extend the subarray by one and recompute its sum directly
            if total == target:
                matches.append((start, end))
    best = float('inf')
    for i in range(len(matches)):
        for j in range(len(matches)):
            s1, e1 = matches[i]
            s2, e2 = matches[j]
            if e1 < s2 or e2 < s1:                                          # the two subarrays must not overlap at all
                length = (e1 - s1 + 1) + (e2 - s2 + 1)
                best = min(best, length)
    return best if best != float('inf') else -1


if __name__ == "__main__":
    print(min_sum_of_lengths([3, 2, 2, 4, 3], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int minSumOfLengths(int[] arr, int target) {
        int n = arr.length;
        List<int[]> matches = new ArrayList<>();
        for (int start = 0; start < n; start++) {
            int total = 0;
            for (int end = start; end < n; end++) {
                total += arr[end];                                               // extend the subarray by one and recompute its sum directly
                if (total == target) matches.add(new int[]{start, end});
            }
        }
        int best = Integer.MAX_VALUE;
        for (int[] m1 : matches) {
            for (int[] m2 : matches) {
                if (m1[1] < m2[0] || m2[1] < m1[0]) {                              // the two subarrays must not overlap at all
                    int length = (m1[1] - m1[0] + 1) + (m2[1] - m2[0] + 1);
                    best = Math.min(best, length);
                }
            }
        }
        return best == Integer.MAX_VALUE ? -1 : best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minSumOfLengths(new int[]{3, 2, 2, 4, 3}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSumOfLengths(vector<int>& arr, int target) {
    int n = (int)arr.size();
    vector<pair<int,int>> matches;
    for (int start = 0; start < n; start++) {
        int total = 0;
        for (int end = start; end < n; end++) {
            total += arr[end];                                                 // extend the subarray by one and recompute its sum directly
            if (total == target) matches.push_back({start, end});
        }
    }
    int best = INT_MAX;
    for (auto& m1 : matches) {
        for (auto& m2 : matches) {
            if (m1.second < m2.first || m2.second < m1.first) {                  // the two subarrays must not overlap at all
                int length = (m1.second - m1.first + 1) + (m2.second - m2.first + 1);
                best = min(best, length);
            }
        }
    }
    return best == INT_MAX ? -1 : best;
}

int main() {
    vector<int> arr = {3, 2, 2, 4, 3};
    cout << minSumOfLengths(arr, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- Every matching subarray is recorded first, in a single O(n squared) pass, since the combination step needs the full list of matches to compare against each other.
- The overlap check (e1 < s2 or e2 < s1) directly tests whether one match ends entirely before the other begins, in either order.
- best only ever decreases, tracking the minimum combined length across every valid non-overlapping pair.

---

## 7. Analyze the Brute Force

Every possible matching subarray is found, and every pair of matches is checked for overlap, so the correct minimum combined length is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) to find every match, plus O(k squared) to compare every pair of the k matches found, which can itself be O(n squared) in the worst case.  
> **Space:** O(k) for storing the matches, up to O(n) in the worst case.

**Limitation:** comparing every pair of matches against each other ignores that, scanning matches in left-to-right order, only the single shortest earlier match ever needs to be remembered and combined with each new match found.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force compares every pair of matches. Instead, use a single variable-size sliding window to find every target-sum match in one linear pass (valid since all values are positive). Alongside it, maintain a running array bestEndingAtOrBefore, where bestEndingAtOrBefore[i] holds the shortest match found anywhere up through index i. Every time a new match completes, look up bestEndingAtOrBefore just before that match's start, combine it with the new match's length if it exists, and update the answer; then update the running array with the new match's length if it improves things.

Slide a variable-size window across arr, growing right and shrinking left whenever the sum exceeds target. Whenever the sum equals target exactly, compute the match's length, check bestEndingAtOrBefore[left - 1] for a combinable earlier match, and update the running best. After processing each position, update bestEndingAtOrBefore at that index with the current running best.

---

## 9. Optimized Solution

Slide a single variable-size window for target-sum matches, combining each new match with the best non-overlapping match found so far.

### Dry run for arr = [3,2,2,4,3], target = 3

| right | arr[right] | sum | left | Match? | Combine check | runningBest | answer |
|---|---|---|---|---|---|---|---|
| 0 | 3 | 3 | 0 | Yes, length 1 | left=0, no earlier match to combine | 1 | inf |
| 1 | 2 | 2 | 1 | No | - | 1 | inf |
| 2 | 2 | 2 | 2 | No | - | 1 | inf |
| 3 | 4 | 0 (after shrinking left to 4) | 4 | No | - | 1 | inf |
| 4 | 3 | 3 | 4 | Yes, length 1 | bestEndingAtOrBefore[3] = 1 (from index 0); combine: 1 + 1 = 2 | 1 | 2 |

> **Final answer**
> 
> The minimum combined length found is 2, matching the expected answer.

**python**

```python
def min_sum_of_lengths(arr, target):
    n = len(arr)
    best_ending_at_or_before = [float('inf')] * n                          # shortest valid subarray ending anywhere from 0 up to this index
    left = 0
    total = 0
    running_best = float('inf')
    answer = float('inf')
    for right in range(n):
        total += arr[right]
        while total > target:                                             # all values are positive, so shrinking only ever decreases the sum
            total -= arr[left]
            left += 1
        if total == target:
            length = right - left + 1
            if left > 0 and best_ending_at_or_before[left - 1] != float('inf'):
                answer = min(answer, best_ending_at_or_before[left - 1] + length)   # combine with the best NON-OVERLAPPING match found so far
            running_best = min(running_best, length)
        best_ending_at_or_before[right] = running_best
    return answer if answer != float('inf') else -1


if __name__ == "__main__":
    print(min_sum_of_lengths([3, 2, 2, 4, 3], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int minSumOfLengths(int[] arr, int target) {
        int n = arr.length;
        int[] bestEndingAtOrBefore = new int[n];                                  // shortest valid subarray ending anywhere from 0 up to this index
        Arrays.fill(bestEndingAtOrBefore, Integer.MAX_VALUE);
        int left = 0;
        int total = 0;
        int runningBest = Integer.MAX_VALUE;
        int answer = Integer.MAX_VALUE;
        for (int right = 0; right < n; right++) {
            total += arr[right];
            while (total > target) {                                               // all values are positive, so shrinking only ever decreases the sum
                total -= arr[left];
                left++;
            }
            if (total == target) {
                int length = right - left + 1;
                if (left > 0 && bestEndingAtOrBefore[left - 1] != Integer.MAX_VALUE) {
                    answer = Math.min(answer, bestEndingAtOrBefore[left - 1] + length);   // combine with the best NON-OVERLAPPING match found so far
                }
                runningBest = Math.min(runningBest, length);
            }
            bestEndingAtOrBefore[right] = runningBest;
        }
        return answer == Integer.MAX_VALUE ? -1 : answer;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minSumOfLengths(new int[]{3, 2, 2, 4, 3}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSumOfLengths(vector<int>& arr, int target) {
    int n = (int)arr.size();
    vector<int> bestEndingAtOrBefore(n, INT_MAX);                               // shortest valid subarray ending anywhere from 0 up to this index
    int left = 0;
    int total = 0;
    int runningBest = INT_MAX;
    int answer = INT_MAX;
    for (int right = 0; right < n; right++) {
        total += arr[right];
        while (total > target) {                                                 // all values are positive, so shrinking only ever decreases the sum
            total -= arr[left];
            left++;
        }
        if (total == target) {
            int length = right - left + 1;
            if (left > 0 && bestEndingAtOrBefore[left - 1] != INT_MAX) {
                answer = min(answer, bestEndingAtOrBefore[left - 1] + length);        // combine with the best NON-OVERLAPPING match found so far
            }
            runningBest = min(runningBest, length);
        }
        bestEndingAtOrBefore[right] = runningBest;
    }
    return answer == INT_MAX ? -1 : answer;
}

int main() {
    vector<int> arr = {3, 2, 2, 4, 3};
    cout << minSumOfLengths(arr, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since left and right each advance forward at most n times total, and the combination lookup is O(1) per match.  
> **Space:** O(n) for the bestEndingAtOrBefore array.

### Why This Works

Because all values are positive, the standard variable-size sliding window correctly finds every subarray summing exactly to target in one linear pass. Since bestEndingAtOrBefore[i] always holds the shortest match ending anywhere from the start through index i, looking it up at (left - 1) the moment a new match [left, right] is found instantly retrieves the best possible NON-OVERLAPPING partner for that match, without ever needing to compare against every individual earlier match directly.

| Case | What happens |
|---|---|
| A new match [left, right] is found (sum == target) | Look up bestEndingAtOrBefore[left - 1]; if it exists, combine it with this match's length and update the answer |
| No match at the current right | bestEndingAtOrBefore[right] simply carries forward the previous running best unchanged |

### Code walkthrough

- bestEndingAtOrBefore is built incrementally, always reflecting the shortest match found up through (and including) the current index.
- The combination check only triggers when left > 0, since a match starting at index 0 has no room for an earlier, non-overlapping match at all.
- runningBest is updated only when a strictly shorter match is found, always representing the best single match seen so far, ready for the next combination check.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (find every match, compare every pair) | O(n squared) or worse | O(n) | Every matching subarray is found, then every pair is compared for overlap |
| Optimized (sliding window + running best-so-far array) | O(n) | O(n) | A single pass finds matches and combines them with the best earlier non-overlapping match in O(1) per match |

---

## 11. Key Takeaways

Tracking a single running "best match so far" value (rather than every individual match) to combine with each newly found match is the same underlying philosophy as Kadane's Algorithm, applied here to enable instant non-overlapping combination checks.

### Common mistakes

- Comparing every pair of matches against each other directly, instead of recognizing that only the single best (shortest) earlier match ever needs remembering.
- Looking up bestEndingAtOrBefore at the wrong index (e.g., at "left" instead of "left - 1"), which could incorrectly allow the two chosen subarrays to overlap by one position.
- Forgetting that all values must be positive for the standard variable-size sliding window to correctly find every target-sum match; with negative values present, a different technique (e.g., prefix sums with a hash map) would be needed instead.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Only one subarray (or none) sums to target anywhere in arr | The answer is -1, since two non-overlapping matches cannot be found |
| Multiple matches exist, but all of them overlap each other | The answer is -1, unless at least one pair happens to not overlap |
| arr has exactly enough length for two minimal non-overlapping matches | The algorithm correctly finds and combines them, as demonstrated in both worked examples |

### Interview tips

- Explicitly connect the "track the best value seen so far" running array to Kadane's Algorithm's core philosophy, since recognizing this shared idea (rather than treating this as an unrelated new technique) demonstrates strong pattern transfer.

> **If The Interviewer Says This, Think This**
> 
> "Find two non-overlapping subarrays matching some condition, minimizing a combined property" points toward finding matches with a sliding window (or similar single-pass technique) while maintaining a running "best match found so far" value, enabling O(1) combination checks as new matches are discovered.

### Interview Follow-up Questions

- How would this extend to finding THREE non-overlapping subarrays instead of two? A second running array, tracking "best combined length of 2 non-overlapping matches ending at or before index i", would need to be built and combined with newly found matches, generalizing the same technique.
- What if arr could contain negative numbers? The standard variable-size sliding window would no longer correctly find every target-sum match; a prefix-sum-based approach with a hash map (tracking earliest/shortest matches per prefix sum) would be needed instead.
- How would you also report the actual two subarrays, not just their combined length? Track the (start, end) indices alongside the length in bestEndingAtOrBefore, and record both matches' indices whenever the answer improves.

### Pattern Connections

- Combines the variable-size sliding window technique (for finding target-sum matches, as in Minimum Size Subarray Sum) with a running "best value so far" array in the spirit of Kadane's Algorithm, enabling efficient non-overlapping combination checks.

> **Complexity Summary**
> 
> Brute force: O(n squared) or worse time, O(n) space.  
> Optimized (sliding window + running best-so-far array): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window (for target-sum matches) combined with a running "best match so far" array
- **Core Idea:** Every time a new target-sum match is found, instantly combine it with the shortest non-overlapping match found so far, tracked via a running array
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Only the single best (shortest) earlier match ever needs remembering, not every individual match, to check for valid combinations
- **Interview Difficulty:** Hard
- **One-line memory trick:** Slide for target-sum matches; combine each with bestEndingAtOrBefore[left - 1]

---

# Practice in the code editor

## Problem

You are given an array of integers arr and an integer target.

You have to find two non-overlapping sub-arrays of arr each with a sum equal target. There can be multiple answers so you have to find an answer where the sum of the lengths of the two sub-arrays is minimum.

Return the minimum sum of the lengths of the two required sub-arrays, or return -1 if you cannot find such two sub-arrays.

A sub-array is a contiguous non-empty part of the array. Two sub-arrays are non-overlapping when they do not share any index; they may be next to each other, so one may end at index i and the other start at index i + 1. All elements are positive, so the sum of a window only grows as it is extended.

Input format: the first line contains two integers n (the length of arr) and target separated by a space. The second line contains the n integers of arr separated by spaces.

Output format: print a single integer, the minimum total length of two non-overlapping sub-arrays that each sum to target, or -1 if two such sub-arrays do not exist.

## Examples

**Example 1**

```
Input:  arr = [3,2,2,4,3], target = 3
Output: 2
```

Only two sub-arrays have sum 3: [3] at index 0 and [3] at index 4. The sum of their lengths is 1 + 1 = 2.
**Example 2**

```
Input:  arr = [7,3,4,7], target = 7
Output: 2
```

Although we have three non-overlapping sub-arrays of sum 7 ([7], [3,4] and [7]), we choose the first and third sub-arrays because the sum of their lengths is 2.
**Example 3**

```
Input:  arr = [4,3,2,6,2,3,4], target = 6
Output: -1
```

We have only one sub-array with sum 6, namely [6], so two sub-arrays cannot be found.

## Constraints

- `1 <= arr.length <= 10^5`
- `1 <= arr[i] <= 1000`
- `1 <= target <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Since all values are positive, a variable-size sliding window finds every subarray summing exactly to target in one linear pass.

</details>

<details><summary>Hint 2</summary>

Track a running array bestEndingAtOrBefore[i], holding the shortest match found anywhere up through index i.

</details>

<details><summary>Hint 3</summary>

Whenever a new match [left, right] completes, look up bestEndingAtOrBefore[left - 1] to instantly find the best non-overlapping partner match, and combine their lengths.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, target;
    cin >> n >> target;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the minimum sum of lengths of two non-overlapping subarrays
    // each summing exactly to target, or -1 if no such pair exists.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum sum of lengths of two non-overlapping subarrays
        // each summing exactly to target, or -1 if no such pair exists.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum sum of lengths of two non-overlapping subarrays
    # each summing exactly to target, or -1 if no such pair exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(' ').map(Number);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Print the minimum sum of lengths of two non-overlapping subarrays
// each summing exactly to target, or -1 if no such pair exists.

```

## Sample test cases

**Test 1**

Input:

```
5 3
3 2 2 4 3
```

Expected output:

```
2
```
**Test 2**

Input:

```
4 7
7 3 4 7
```

Expected output:

```
2
```
**Test 3**

Input:

```
7 6
4 3 2 6 2 3 4
```

Expected output:

```
-1
```

