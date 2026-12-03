# Maximum Sum of 3 Non-Overlapping Subarrays

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: resumming every triple of window positions versus fixing the middle window and precomputing the best left/right neighbors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-sum-of-3-non-overlapping-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-sum-of-3-non-overlapping-subarrays

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, find three non-overlapping subarrays, each of length exactly k, that together maximize the sum of their elements. Return the starting indices of the three subarrays, in increasing order; if multiple answers tie for the maximum sum, return the lexicographically smallest set of indices.

![](../images/maximum-sum-of-3-non-overlapping-subarrays/1785011516656-986075637.png)

*Precompute the best window to the left and to the right of every position, then try every possible middle window*

| Aspect | Detail |
|---|---|
| Input | An integer array nums, and an integer k (the fixed length of each of the 3 subarrays) |
| Output | The 3 starting indices (in increasing order) of the non-overlapping, length-k subarrays achieving the maximum combined sum |
| Goal | Find this without checking every possible triple of starting positions directly |
| Constraints | 1 <= nums.length <= 2 * 10^4; 1 <= nums[i] < 2^16; 1 <= k <= floor(nums.length / 3) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every subarray has a FIXED length k | Precompute every length-k window's sum once with a fixed-size sliding window |
| Need the best combination of 3 non-overlapping windows | Fix the position of the MIDDLE window, and independently find the best window entirely to its left and entirely to its right |
| Ties must be broken toward the lexicographically SMALLEST index set | When scanning for the best window to the left, keep the earliest index on a tie; when scanning from the right, also prefer the earliest index on a tie (using >=, not >) |

---

## 3. Understand the Problem

Given nums and k, choose 3 non-overlapping subarrays of length k each, maximizing their combined sum, returning the lexicographically smallest set of starting indices if there's a tie.

> **Analogy: Picking the Best 3 Non-Overlapping Ad Slots on a Timeline**
> 
> Like scheduling 3 non-overlapping advertising slots of a fixed duration along a timeline of varying viewership numbers, wanting the 3 slots that together capture the most total viewers. Rather than checking every possible combination of 3 slot positions, precomputing "the best single slot to the left of here" and "the best single slot to the right of here" for every position lets every possible middle slot be paired instantly with its best possible neighbors.

![](../images/maximum-sum-of-3-non-overlapping-subarrays/1785011518555-25959706.png)

*For every possible middle window position, the best left and right neighbors are looked up in O(1)*

---

## 4. Understand with Examples

### Example: nums = [1,2,1,2,6,7,5,1], k = 2

| Step | Result | Why |
|---|---|---|
| Window sums (length 2): [3,3,3,8,13,12,6] at starting indices 0-6 | windowSums computed | Each value is the sum of 2 consecutive elements starting at that index |
| Trying middle window at index 3 (sum 8): best left is index 0 (sum 3), best right is index 5 (sum 12) | Combined sum: 3 + 8 + 12 = 23 | This combination beats every other choice of middle window position |
| Answer | [0, 3, 5] | These 3 non-overlapping length-2 windows achieve the maximum combined sum of 23 |

### Example: nums = [1,2,1,2,1,2,1,2,1], k = 2

| Step | Result | Why |
|---|---|---|
| All length-2 windows here sum to either 3 or 3 (mostly tied values) | Many ties exist | Multiple combinations of 3 non-overlapping windows achieve the same maximum sum |
| Answer | [0, 2, 4] | Among all tied maximum-sum combinations, this is the lexicographically smallest set of starting indices |

---

## 5. How Should We Think?

Before checking every possible triple of window positions directly, notice that fixing the MIDDLE window's position turns the remaining choice into two completely independent, simpler sub-problems.

> 💡 **Building the Intuition**
> 
> Observation 1: Every length-k window's sum can be precomputed once with a standard fixed-size sliding window, in O(n) total.  
>   
> Observation 2: If the middle window's position is fixed, the best possible left window is simply the highest-sum window entirely before it, and the best possible right window is simply the highest-sum window entirely after it -- these two choices don't affect each other at all once the middle is fixed.  
>   
> Observation 3: Precompute left[i] (the index of the best window anywhere in [0, i]) and right[i] (the index of the best window anywhere in [i, end]) once, in O(n) total, using two more linear passes.  
>   
> Observation 4: For every possible middle window position j (ranging only over positions that leave room for both a left and a right window), look up left[j-k] and right[j+k] in O(1), combine their sums with windowSums[j], and track the overall best combination.  
>   
> Recognizing that fixing the middle window decouples the left and right choices completely is the key insight that turns an apparently cubic search into three linear passes.

This is a "fix the middle, precompute the best neighbors independently" technique, building on the fixed-size sliding window sum precomputation seen throughout this category, plus two auxiliary best-so-far arrays (one scanning left to right, one right to left).

---

## 6. Brute Force Solution

For every possible triple of non-overlapping starting positions, sum all three windows directly and track the best combination.

### Step by step algorithm

- For every possible starting index i of the first window, every possible starting index j of the second window (at least k positions after i), and every possible starting index l of the third window (at least k positions after j), sum all three windows directly.
- Track the combination with the highest total sum, preferring the lexicographically smallest indices on a tie by only updating on a STRICTLY greater sum.

**python**

```python
def max_sum_of_three_subarrays(nums, k):
    n = len(nums)
    best_sum = -1
    best_indices = []
    for i in range(n - k + 1):
        for j in range(i + k, n - k + 1):
            for l in range(j + k, n - k + 1):
                total = sum(nums[i:i + k]) + sum(nums[j:j + k]) + sum(nums[l:l + k])   # sum all three windows directly, from scratch
                if total > best_sum:
                    best_sum = total
                    best_indices = [i, j, l]
    return best_indices


if __name__ == "__main__":
    print(max_sum_of_three_subarrays([1, 2, 1, 2, 6, 7, 5, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int[] maxSumOfThreeSubarrays(int[] nums, int k) {
        int n = nums.length;
        int bestSum = -1;
        int[] bestIndices = new int[3];
        for (int i = 0; i + k <= n; i++) {
            for (int j = i + k; j + k <= n; j++) {
                for (int l = j + k; l + k <= n; l++) {
                    int total = 0;
                    for (int x = i; x < i + k; x++) total += nums[x];                        // sum all three windows directly, from scratch
                    for (int x = j; x < j + k; x++) total += nums[x];
                    for (int x = l; x < l + k; x++) total += nums[x];
                    if (total > bestSum) {
                        bestSum = total;
                        bestIndices = new int[]{i, j, l};
                    }
                }
            }
        }
        return bestIndices;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maxSumOfThreeSubarrays(new int[]{1, 2, 1, 2, 6, 7, 5, 1}, 2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maxSumOfThreeSubarrays(vector<int>& nums, int k) {
    int n = (int)nums.size();
    int bestSum = -1;
    vector<int> bestIndices;
    for (int i = 0; i + k <= n; i++) {
        for (int j = i + k; j + k <= n; j++) {
            for (int l = j + k; l + k <= n; l++) {
                int total = 0;
                for (int x = i; x < i + k; x++) total += nums[x];                          // sum all three windows directly, from scratch
                for (int x = j; x < j + k; x++) total += nums[x];
                for (int x = l; x < l + k; x++) total += nums[x];
                if (total > bestSum) {
                    bestSum = total;
                    bestIndices = {i, j, l};
                }
            }
        }
    }
    return bestIndices;
}

int main() {
    vector<int> nums = {1, 2, 1, 2, 6, 7, 5, 1};
    vector<int> res = maxSumOfThreeSubarrays(nums, 2);
    for (int x : res) cout << x << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The three nested loops enforce non-overlap directly, since each subsequent starting index must be at least k positions after the previous window began.
- Each window's sum is recomputed directly from nums for every triple, since this brute force does not yet share any precomputed sums.
- Using a strict > comparison (not >=) when updating bestSum naturally keeps the first (lexicographically smallest, since indices are tried in increasing order) combination found among ties.

---

## 7. Analyze the Brute Force

Every possible triple of non-overlapping window positions is checked directly, so the correct maximum combination is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed * k) in the worst case, from the three nested position loops combined with summing each window directly.  
> **Space:** O(1) extra.

**Limitation:** resumming every window from scratch for every triple, and recombining every possible left/middle/right choice together, ignores that the best left and right window for ANY fixed middle position can each be precomputed once and reused.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force recomputes everything for every triple of positions. Instead, precompute windowSums once with a fixed-size sliding window. Then precompute left[i] (best window index in [0,i]) with one linear pass, and right[i] (best window index in [i,end]) with another. Finally, iterate over every possible middle window position j, looking up left[j-k] and right[j+k] in O(1) each, to find the best overall combination in a single additional linear pass.

Build windowSums with a fixed-size sliding window. Build left[] scanning left to right, tracking the best (strictly greatest, earliest-on-tie) window index seen so far. Build right[] scanning right to left, tracking the best (using >= to prefer the earliest index on a tie) window index seen so far. Then scan every valid middle position j, combining windowSums[left[j-k]], windowSums[j], and windowSums[right[j+k]], tracking the best combination.

---

## 9. Optimized Solution

Precompute window sums, then best-left and best-right arrays, then scan every possible middle window position.

### Dry run for nums = [1,2,1,2,6,7,5,1], k = 2

| Step | Values |
|---|---|
| windowSums (indices 0-6) | [3, 3, 3, 8, 13, 12, 6] |
| left[] (best index in [0,i], earliest on tie) | [0, 0, 0, 3, 4, 4, 4] |
| right[] (best index in [i,end], earliest on tie) | [4, 4, 4, 4, 4, 5, 6] |

| Middle j | left[j-k] | right[j+k] | Combined sum | Best so far |
|---|---|---|---|---|
| 2 | left[0]=0 | right[4]=4 | windowSums[0]+windowSums[2]+windowSums[4] = 3+3+13 = 19 | [0,2,4], 19 |
| 3 | left[1]=0 | right[5]=5 | windowSums[0]+windowSums[3]+windowSums[5] = 3+8+12 = 23 | [0,3,5], 23 |
| 4 | left[2]=0 | right[6]=6 | windowSums[0]+windowSums[4]+windowSums[6] = 3+13+6 = 22 | [0,3,5], 23 (unchanged) |

> **Final answer**
> 
> The best combination found is [0, 3, 5] with total sum 23, matching the expected answer.

**python**

```python
def max_sum_of_three_subarrays(nums, k):
    n = len(nums)
    num_windows = n - k + 1
    window_sums = [0] * num_windows                                        # windowSums[i] = sum of nums[i:i+k], built with a fixed-size sliding window
    total = sum(nums[:k])
    window_sums[0] = total
    for i in range(k, n):
        total += nums[i] - nums[i - k]
        window_sums[i - k + 1] = total

    left = [0] * num_windows                                                # left[i] = index of the best (earliest-on-tie) window in [0, i]
    best_left = 0
    for i in range(num_windows):
        if window_sums[i] > window_sums[best_left]:
            best_left = i
        left[i] = best_left

    right = [0] * num_windows                                               # right[i] = index of the best (earliest-on-tie) window in [i, end]
    best_right = num_windows - 1
    for i in range(num_windows - 1, -1, -1):
        if window_sums[i] >= window_sums[best_right]:                      # >= keeps the EARLIEST index among ties, for lexicographically smallest results
            best_right = i
        right[i] = best_right

    best_sum = -1
    result = []
    for j in range(k, num_windows - k):                                   # try every possible position for the MIDDLE window
        l, r = left[j - k], right[j + k]
        total = window_sums[l] + window_sums[j] + window_sums[r]
        if total > best_sum:
            best_sum = total
            result = [l, j, r]
    return result


if __name__ == "__main__":
    print(max_sum_of_three_subarrays([1, 2, 1, 2, 6, 7, 5, 1], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int[] maxSumOfThreeSubarrays(int[] nums, int k) {
        int n = nums.length;
        int numWindows = n - k + 1;
        int[] windowSums = new int[numWindows];                                   // windowSums[i] = sum of nums[i..i+k-1], built with a fixed-size sliding window
        int total = 0;
        for (int i = 0; i < k; i++) total += nums[i];
        windowSums[0] = total;
        for (int i = k; i < n; i++) {
            total += nums[i] - nums[i - k];
            windowSums[i - k + 1] = total;
        }

        int[] left = new int[numWindows];                                          // left[i] = index of the best (earliest-on-tie) window in [0, i]
        int bestLeft = 0;
        for (int i = 0; i < numWindows; i++) {
            if (windowSums[i] > windowSums[bestLeft]) bestLeft = i;
            left[i] = bestLeft;
        }

        int[] right = new int[numWindows];                                        // right[i] = index of the best (earliest-on-tie) window in [i, end]
        int bestRight = numWindows - 1;
        for (int i = numWindows - 1; i >= 0; i--) {
            if (windowSums[i] >= windowSums[bestRight]) bestRight = i;             // >= keeps the EARLIEST index among ties, for lexicographically smallest results
            right[i] = bestRight;
        }

        int bestSum = -1;
        int[] result = new int[3];
        for (int j = k; j <= numWindows - 1 - k; j++) {                            // try every possible position for the MIDDLE window
            int l = left[j - k], r = right[j + k];
            int sum3 = windowSums[l] + windowSums[j] + windowSums[r];
            if (sum3 > bestSum) {
                bestSum = sum3;
                result = new int[]{l, j, r};
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maxSumOfThreeSubarrays(new int[]{1, 2, 1, 2, 6, 7, 5, 1}, 2)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maxSumOfThreeSubarrays(vector<int>& nums, int k) {
    int n = (int)nums.size();
    int numWindows = n - k + 1;
    vector<int> windowSums(numWindows);                                          // windowSums[i] = sum of nums[i..i+k-1], built with a fixed-size sliding window
    int total = 0;
    for (int i = 0; i < k; i++) total += nums[i];
    windowSums[0] = total;
    for (int i = k; i < n; i++) {
        total += nums[i] - nums[i - k];
        windowSums[i - k + 1] = total;
    }

    vector<int> left(numWindows);                                                 // left[i] = index of the best (earliest-on-tie) window in [0, i]
    int bestLeft = 0;
    for (int i = 0; i < numWindows; i++) {
        if (windowSums[i] > windowSums[bestLeft]) bestLeft = i;
        left[i] = bestLeft;
    }

    vector<int> right(numWindows);                                               // right[i] = index of the best (earliest-on-tie) window in [i, end]
    int bestRight = numWindows - 1;
    for (int i = numWindows - 1; i >= 0; i--) {
        if (windowSums[i] >= windowSums[bestRight]) bestRight = i;                  // >= keeps the EARLIEST index among ties, for lexicographically smallest results
        right[i] = bestRight;
    }

    int bestSum = -1;
    vector<int> result(3);
    for (int j = k; j <= numWindows - 1 - k; j++) {                                // try every possible position for the MIDDLE window
        int l = left[j - k], r = right[j + k];
        int sum3 = windowSums[l] + windowSums[j] + windowSums[r];
        if (sum3 > bestSum) {
            bestSum = sum3;
            result = {l, j, r};
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 2, 1, 2, 6, 7, 5, 1};
    vector<int> res = maxSumOfThreeSubarrays(nums, 2);
    for (int x : res) cout << x << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), across the four linear passes (window sums, left array, right array, middle scan) combined.  
> **Space:** O(n) for the three auxiliary arrays.

### Why This Works

Once the middle window's position is fixed, the choice of left window (anywhere before it) and right window (anywhere after it) are completely independent of each other, so each can be optimized separately and combined. left[i] and right[i] precompute exactly these independent optimal choices for every possible position, letting every middle position be evaluated in O(1) using simple array lookups rather than a fresh scan.

| Case | What happens |
|---|---|
| Building left[] (left to right, strict >) | Keeps the EARLIEST index among ties, since ties are only replaced by a strictly greater sum |
| Building right[] (right to left, using >=) | Also keeps the EARLIEST index among ties, since scanning right-to-left with >= lets an equally-good, more-leftward index overwrite a later one |

### Code walkthrough

- windowSums is built with the standard fixed-size sliding window technique seen throughout this category (add the entering element, subtract the leaving one).
- left[] uses a strict > when updating bestLeft, naturally preferring the earliest index when sums tie (since a later equal sum won't override an earlier one).
- right[] uses >= (not >) specifically so that, scanning from the right, an equally good but more-leftward window correctly overwrites bestRight, ensuring the leftmost tie is kept there too.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (resum every triple of positions) | O(n cubed * k) | O(1) extra | Every possible triple of non-overlapping window positions is checked directly, resumming each window from scratch |
| Optimized (fix the middle, precompute best left/right) | O(n) | O(n) | Four linear passes: window sums, best-left array, best-right array, and the final middle scan |

---

## 11. Key Takeaways

Fixing the middle element of a 3-way combination and precomputing the best choice independently on each side is a broadly reusable technique whenever a problem asks for an optimal combination of several non-overlapping, mutually independent pieces.

### Common mistakes

- Using > instead of >= when building the right[] array, which would incorrectly keep a LATER index on a tie instead of the required lexicographically smallest (earliest) one.
- Forgetting to bound the middle window's position (j must leave room for both a valid left window and a valid right window), leading to out-of-bounds lookups.
- Recomputing window sums with a fresh O(k) summation at each position instead of using the fixed-size sliding window's O(1) incremental update.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Multiple combinations tie for the maximum sum | The lexicographically smallest set of starting indices is returned, thanks to the careful tie-breaking in both left[] and right[] |
| nums.length is exactly 3*k | Only one valid combination of 3 non-overlapping windows exists at all: [0, k, 2k] |
| All elements are identical | Every combination ties in sum, so the lexicographically smallest (leftmost-possible) combination is returned |

### Interview tips

- Explicitly explain the "fix the middle, the left and right choices become independent" insight before coding, since it's the key structural realization that makes this problem tractable in linear time.

> **If The Interviewer Says This, Think This**
> 
> "Find k non-overlapping fixed-length windows maximizing a combined property" (especially for small, fixed k like 2 or 3) points toward fixing one window's position and precomputing the best choices for the others independently, using auxiliary best-so-far arrays.

### Interview Follow-up Questions

- How would this generalize to finding 4 or more non-overlapping windows? The "fix one, precompute the rest" technique becomes harder to apply directly with more pieces; a more general DP over "best combined sum using the first i windows, having placed j of the k required subarrays" would be needed instead.
- What if the subarrays could have variable (not fixed) length? This changes the problem substantially, since a fixed-size sliding window can no longer precompute all relevant sums in a simple array; a different DP formulation would be required.
- How would you verify the lexicographic tie-breaking is correct in all cases? Construct a test case with multiple genuinely tied maximum-sum combinations and confirm the leftmost one is returned, paying particular attention to the >= in the right[] construction.

### Pattern Connections

- Builds on the fixed-size sliding window sum precomputation used throughout Kadane's Algorithm and Sliding Window problems, combined with a "fix one piece, precompute the optimal choice for the others independently" technique reusable in other fixed-k combination problems.

> **Complexity Summary**
> 
> Brute force: O(n cubed * k) time, O(1) space.  
> Optimized (fix the middle, precompute left/right): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window sums, combined with precomputed best-window-to-the-left and best-window-to-the-right arrays
- **Core Idea:** Fixing the middle window's position makes the best left and right window choices completely independent, letting every middle position be evaluated in O(1)
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Once the middle window is fixed, the optimal left and right windows can be looked up independently via precomputed best-so-far arrays
- **Interview Difficulty:** Hard
- **One-line memory trick:** Precompute windowSums, left[] (best before i), right[] (best from i onward); scan every middle position

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, find three non-overlapping subarrays of length k with maximum sum and return them.

Return the result as a list of indices representing the starting position of each interval (0-indexed). If there are multiple answers, return the lexicographically smallest one.

Each subarray is a contiguous block of exactly k elements, and no element may belong to more than one of the three subarrays. The three starting indices are reported in increasing order. Lexicographically smallest means: among all triples with the maximum total sum, choose the one with the smallest first index, then the smallest second index among those, then the smallest third index.

Input format: the first line contains two integers n and k, the length of nums and the subarray length. The second line contains the n integers of nums separated by spaces.

Output format: print the three starting indices in increasing order on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,2,1,2,6,7,5,1], k = 2
Output: [0,3,5]
```

Subarrays [1, 2], [2, 6], [7, 5] correspond to the starting indices [0, 3, 5], with total 3 + 8 + 12 = 23. We could have also taken [2, 1] starting at index 1, which gives the same total, but an answer of [1, 3, 5] would be lexicographically larger.
**Example 2**

```
Input:  nums = [1,2,1,2,1,2,1,2,1], k = 2
Output: [0,2,4]
```

Every window of length 2 sums to 3, so any three non-overlapping windows give the maximum total 9. The lexicographically smallest choice of starting indices is [0, 2, 4].

## Constraints

- `1 <= nums.length <= 2 * 10^4`
- `1 <= nums[i] < 2^16`
- `1 <= k <= floor(nums.length / 3)`

## Hints

<details><summary>Hint 1</summary>

Precompute the sum of every length-k window once with a fixed-size sliding window.

</details>

<details><summary>Hint 2</summary>

Precompute left[i] (index of the best window in [0, i]) and right[i] (index of the best window in [i, end]), each with one linear pass.

</details>

<details><summary>Hint 3</summary>

For every possible middle window position, combine it with its precomputed best left and right neighbors in O(1), tracking the overall best combination.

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
    // Print the 3 starting indices (space-separated, increasing order) of
    // the non-overlapping length-k subarrays maximizing the combined sum.
    // On ties, print the lexicographically smallest set of indices.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the 3 starting indices (space-separated, increasing order) of
        // the non-overlapping length-k subarrays maximizing the combined sum.
        // On ties, print the lexicographically smallest set of indices.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the 3 starting indices (space-separated, increasing order) of
    # the non-overlapping length-k subarrays maximizing the combined sum.
    # On ties, print the lexicographically smallest set of indices.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the 3 starting indices (space-separated, increasing order) of
// the non-overlapping length-k subarrays maximizing the combined sum.
// On ties, print the lexicographically smallest set of indices.

```

## Sample test cases

**Test 1**

Input:

```
8 2
1 2 1 2 6 7 5 1
```

Expected output:

```
0 3 5
```
**Test 2**

Input:

```
9 2
1 2 1 2 1 2 1 2 1
```

Expected output:

```
0 2 4
```

