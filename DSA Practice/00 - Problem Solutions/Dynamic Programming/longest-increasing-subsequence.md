# Longest Increasing Subsequence

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: dynamic programming, binary search · Category: Dynamic Programming

> Brute force to optimized: O(n squared) DP scanning every earlier index versus an O(n log n) tails array with binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-increasing-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-increasing-subsequence

## 1. Problem Statement

**Problem Summary:** Given an integer array nums, return the length of the longest strictly increasing subsequence (elements need not be contiguous, but must appear in the same relative order and be strictly increasing).

![](../images/longest-increasing-subsequence/1785433265897-626862568.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums array |
| Output | Length of the longest strictly increasing subsequence |
| Key Insight | Maintaining the smallest possible "tail" value for every achievable subsequence length allows binary search to place each new number in O(log n) |
| Constraints | Up to 2500 numbers |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest increasing subsequence" | A well-known DP problem with an O(n squared) direct solution, and a faster O(n log n) solution using a cleverly maintained "tails" array plus binary search |

---

## 3. Understand the Problem

A direct DP defines dp[i] as the length of the longest increasing subsequence ENDING exactly at index i, built from every earlier index j where nums[j] is smaller. A faster approach instead maintains an array "tails", where tails[k] is the SMALLEST possible value that could end an increasing subsequence of length k+1 seen so far; processing numbers left to right and binary searching for each number's correct position in tails maintains this invariant in O(log n) per number.

> **Analogy: Keeping the Most "Promising" Ending Value for Each Possible Streak Length**
> 
> Picture tracking, for every possible streak length achieved so far, the SMALLEST possible ending value for a streak of that length, since a smaller ending value leaves more room for future numbers to extend it. Each new number either extends the longest streak so far, or improves (lowers) the ending value of some shorter streak, found via a quick bisecting search.

![](../images/longest-increasing-subsequence/1785433267797-277811858.png)

*The tails array tracks the smallest ending value for each achievable subsequence length, updated via binary search*

---

## 4. Understand with Examples

### Example: nums = [10, 9, 2, 5, 3, 7, 101, 18]

Result: 4 (subsequence 2, 3, 7, 18 or 2, 3, 7, 101).

### Example: nums = [0, 1, 0, 3, 2, 3]

Result: 4.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A direct O(n squared) DP defines dp[i] as the LIS ending at index i, built from every earlier smaller-valued index, but this revisits many index pairs.  
>   
> Observation 2: Maintaining an array "tails", where tails[k] holds the SMALLEST possible ending value achievable for an increasing subsequence of length k+1, captures everything needed without tracking every individual subsequence explicitly.  
>   
> Observation 3: For each new number, binary searching tails for the first position where the number could replace an existing (larger) tail value, or extend the array if it is larger than every current tail, correctly maintains this invariant.  
>   
> Observation 4: The FINAL LENGTH of the tails array (not its contents, which do not represent an actual valid subsequence) is exactly the length of the longest increasing subsequence.

This leads to maintaining a tails array and binary searching for each number's insertion point, achieving O(n log n) overall.

---

## 6. Brute Force Solution

Use direct O(n squared) DP: dp[i] is the LIS length ending at index i, built by scanning every earlier index j and checking if nums[j] is smaller.

**python**

```python
def length_of_lis_on2(nums):
    n = len(nums)
    dp = [1] * n
    for i in range(1, n):
        for j in range(i):
            if nums[j] < nums[i]:
                dp[i] = max(dp[i], dp[j] + 1)                  # extend the best subsequence ending at j
    return max(dp)
```

**java**

```java
// Conceptually: for each index i, scan every earlier index j, checking
// if nums[j] < nums[i], and extend the best subsequence ending at j.
// Correct, and works fine for smaller inputs, but costs O(n^2), slower
// than the tails-array approach for larger inputs.
```

### Why the code is written this way

- Scanning every earlier index directly implements the "ending at i" DP definition clearly.
- This costs O(n squared), correct but slower than needed; maintaining a tails array with binary search achieves O(n log n) instead.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(n) for the dp array.

**Limitation:** maintaining a tails array with binary search per number brings this down to O(n log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain an initially empty array tails. For each number in nums, binary search tails for the leftmost position where the current number could be inserted to keep tails sorted (a lower-bound search). If that position is at the end of tails, append the number (it extends the longest subsequence found so far). Otherwise, overwrite tails at that position with the current number (it improves, meaning lowers, the ending value for a subsequence of that length, without changing the achieved length itself). After processing all numbers, the LENGTH of tails is the answer.

Maintain a tails array, binary searching for each number's correct position to either extend or improve it.

---

## 9. Optimized Solution

### Dry run for nums = [10, 9, 2, 5, 3, 7, 101, 18]

| Number | tails after processing |
|---|---|
| 10 | [10] |
| 9 | [9] (9 replaces 10, a smaller tail for length 1) |
| 2 | [2] (2 replaces 9, an even smaller tail) |
| 5 | [2, 5] (extends) |
| 3 | [2, 3] (3 replaces 5) |
| 7 | [2, 3, 7] (extends) |
| 101 | [2, 3, 7, 101] (extends) |
| 18 | [2, 3, 7, 18] (18 replaces 101), final length 4 |

**python**

```python
import bisect

def length_of_lis(nums):
    tails = []
    for n in nums:
        idx = bisect.bisect_left(tails, n)                   # find insertion point
        if idx == len(tails):
            tails.append(n)                                        # extends the longest subsequence
        else:
            tails[idx] = n                                          # improves (lowers) a tail value
    return len(tails)
```

**java**

```java
import java.util.*;

public class Main {
    static int lengthOfLIS(int[] nums) {
        List<Integer> tails = new ArrayList<>();
        for (int n : nums) {
            int lo = 0, hi = tails.size();
            while (lo < hi) {                                          // binary search insertion point
                int mid = (lo + hi) / 2;
                if (tails.get(mid) < n) lo = mid + 1; else hi = mid;
            }
            if (lo == tails.size()) tails.add(n);                        // extends the longest subsequence
            else tails.set(lo, n);                                          // improves (lowers) a tail value
        }
        return tails.size();
    }
}
```

**cpp**

```cpp
int lengthOfLIS(vector<int>& nums) {
    vector<int> tails;
    for (int n : nums) {
        auto it = lower_bound(tails.begin(), tails.end(), n);        // binary search insertion point
        if (it == tails.end()) tails.push_back(n);                     // extends the longest subsequence
        else *it = n;                                                     // improves (lowers) a tail value
    }
    return tails.size();
}
```

### Why This Works

The tails array always stays sorted and represents, at every point, the smallest achievable ending value for every subsequence length seen so far; replacing a larger tail with a smaller equal-length ending value never reduces the achievable length, and can only help future numbers extend further, so the final length of tails correctly equals the true longest increasing subsequence length, even though the CONTENTS of tails do not represent one single actual valid subsequence.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), a binary search per number.  
> **Space:** O(n) for the tails array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| O(n squared) DP, scan every earlier index | O(n squared) | O(n) | Correct, and often accepted, but slower. |
| Tails array with binary search | O(n log n) | O(n) | The optimal, more impressive solution. |

---

## 11. Key Takeaways

Longest Increasing Subsequence is a landmark DP problem with a well-known faster alternative: maintaining the smallest achievable tail per length, using binary search.

### Common Mistakes

- Believing the final tails array itself represents an actual longest increasing subsequence (it does not, only its LENGTH is meaningful).
- Using an upper-bound search instead of a lower-bound (leftmost) search, which would incorrectly handle duplicate values for the STRICTLY increasing requirement.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All numbers strictly increasing already | The answer is the full array length. |
| All numbers identical | The answer is 1 (a single element, since strictly increasing forbids repeats). |

### Interview Tips

Explicitly stating "the tails array is a bookkeeping trick, not an actual subsequence" prevents a very common misunderstanding of this technique when explaining it.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"longest increasing subsequence, can you do better than O(n squared)"**, think: a tails array maintained via binary search, O(n log n).

### Interview Follow-up Questions

- How would you reconstruct one actual longest increasing subsequence, not just its length, using this same technique?

### Pattern Connections

- Russian Doll Envelopes and Longest Chain of Pairs, both build on this same tails-array binary search technique.

> **Complexity Summary**
> 
> The O(n squared) DP approach is correct and simpler; the tails-array approach costs O(n log n), the optimal solution for this problem.

---

## 12. Final Summary

- **Pattern:** maintaining the smallest achievable "tail" value per subsequence length, updated via binary search.
- **Core Idea:** each number either extends the tails array (a new longest length) or replaces a tail to improve future extensibility.
- **Time:** O(n squared) for the direct DP, O(n log n) for the tails-array approach.
- **Space:** O(n) for both.
- **Most Important Observation:** the tails array's length, not its contents, is the meaningful answer.
- **Interview Difficulty:** a classic, frequently asked medium-level DP problem with a well-known faster twist.
- **One line memory trick:** smallest tail per length, found by binary search.

---

# Practice in the code editor

## Problem

Given an integer array nums, return the length of the longest strictly increasing subsequence.

A subsequence is an array that can be derived from another array by deleting some or no elements without changing the order of the remaining elements. For example, [3,6,2,7] is a subsequence of the array [0,3,1,6,2,2,7].

Strictly increasing means every element is larger than the one before it, so equal values cannot both be used.

Follow up: Can you come up with an algorithm that runs in O(n log(n)) time complexity?

Input format: The first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the length of the longest strictly increasing subsequence.

## Examples

**Example 1**

```
Input:  nums = [10,9,2,5,3,7,101,18]
Output: 4
```

The longest increasing subsequence is [2,3,7,101], therefore the length is 4.
**Example 2**

```
Input:  nums = [0,1,0,3,2,3]
Output: 4
```

One longest increasing subsequence is [0,1,2,3], so the length is 4.

## Constraints

- `1 <= nums.length <= 2500`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

A direct DP defines dp[i] as the LIS ending at index i, costing O(n squared).

</details>

<details><summary>Hint 2</summary>

A faster approach maintains a tails array: the smallest ending value achievable for each subsequence length.

</details>

<details><summary>Hint 3</summary>

Binary search for each number's insertion point in tails; the final length of tails is the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8
10 9 2 5 3 7 101 18
```

Expected output:

```
4
```

