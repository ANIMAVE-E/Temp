# Wiggle Subsequence

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: greedy, array, dynamic-programming · Category: Greedy

> Brute force to optimized: recursively exploring every subsequence versus tracking two running counters (up-ending, down-ending lengths) in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/wiggle-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/wiggle-subsequence

## 1. Problem Statement

**Problem Summary:** A wiggle sequence is one where consecutive differences strictly alternate between positive and negative (the first difference may be either). Given an integer array nums, return the length of the LONGEST wiggle subsequence (elements need not be contiguous, but must preserve their relative order).

![](../images/wiggle-subsequence/1785426427794-881557408.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of integers |
| Output | The length of the longest wiggle subsequence |
| Goal | Compute this in a single greedy pass, tracking two running lengths |
| Constraints | 1 <= nums.length <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest alternating up/down subsequence" | Track two running lengths, one ending on an upswing, one ending on a downswing, updated greedily |
| Only the DIRECTION of change matters, not the magnitude | A single pass comparing consecutive elements suffices, no need for full subsequence enumeration |

---

## 3. Understand the Problem

A wiggle subsequence alternates strictly between going up and going down at each step. Only the direction (not the size) of each change matters, so tracking two running counts, the longest wiggle subsequence ending on an "up" move and the longest ending on a "down" move, and updating them as each new element is processed, captures everything needed.

> **Analogy: Counting the Longest Zigzag Path Up and Down a Staircase**
> 
> Picture walking along a staircase where steps go up and down unevenly, and wanting the longest path where each step strictly alternates direction from the last (up, then down, then up, and so on). Tracking, at each point, "the longest such zigzag ending with an upstep here" and "ending with a downstep here" lets you build the answer incrementally.

![](../images/wiggle-subsequence/1785426429422-658233220.png)

*Two running counts, "up" and "down," updated based on whether the current comparison rises or falls*

---

## 4. Understand with Examples

### Example: nums = [1, 7, 4, 9, 2, 5]

Result: 6. The entire sequence 1,7,4,9,2,5 already alternates up,down,up,down,up perfectly.

---

## 5. How Should We Think?

Before considering every possible subsequence, notice that only two running quantities are ever needed: the length of the longest wiggle subsequence ending in an "up" move so far, and ending in a "down" move so far, both updateable in O(1) per element as the array is scanned once.

> 💡 **Building the Intuition**
> 
> Observation 1: If the current element is GREATER than the previous one, any wiggle subsequence ending in a "down" move up to the previous element can be extended by this new "up" move, giving a new candidate "up" length of (previous down length + 1).  
>   
> Observation 2: Symmetrically, if the current element is SMALLER, any wiggle subsequence ending in an "up" move can be extended by this new "down" move.  
>   
> Observation 3: If the current element EQUALS the previous one, neither running length changes, since a flat (non-strict) step cannot extend a wiggle sequence.  
>   
> Observation 4: Maintaining both "up" and "down" running lengths throughout a single pass, and taking their maximum at the end, correctly gives the length of the longest wiggle subsequence.

This leads to a single pass: maintain up and down counters (both starting at 1); for each comparison, update up = down+1 on an increase, or down = up+1 on a decrease. The final answer is the maximum of up and down.

---

## 6. Brute Force Solution

Try every possible subsequence (via subset selection or recursive choice), checking if it strictly alternates up and down, tracking the longest valid one found.

### Step by step algorithm

- Recursively decide, for each element, whether to include it in the subsequence being built.
- When including an element, check that it correctly continues the alternating up/down pattern relative to the last included element.
- Track the maximum length of any valid wiggle subsequence found across all choices.

**python**

```python
def wiggle_max_length_brute(nums):
    n = len(nums)
    best = [1]

    def helper(i, last_val, last_diff, length):
        best[0] = max(best[0], length)
        for j in range(i, n):                             # try including every later element
            diff = nums[j] - last_val
            if diff != 0 and (last_diff == 0 or (diff > 0) != (last_diff > 0)):
                helper(j + 1, nums[j], diff, length + 1)

    for start in range(n):                                    # try every possible starting element
        helper(start + 1, nums[start], 0, 1)
    return best[0]
```

**java**

```java
// Conceptually: recursively try including or excluding each element,
// checking the strict up/down alternation condition, tracking the maximum
// valid subsequence length found. Correct, but explores exponentially many
// subsequence choices.
```

### Why the code is written this way

- Trying every possible subsequence directly implements the definition, guaranteed correct.
- This costs exponential time, since every element could be included or excluded, far too slow beyond small inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential.  
> **Space:** O(n) recursion depth.

**Limitation:** only the direction of each consecutive comparison matters, so tracking two running lengths (up and down) in a single O(n) pass replaces the exponential subsequence search entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every subsequence is unnecessary: the ONLY thing that matters when extending a wiggle subsequence is whether the next comparison continues the alternation correctly, which is a purely LOCAL, directional fact, not something requiring global subsequence enumeration.  
>   
> The two-counter DP-like approach: maintain up (longest wiggle subsequence ending in an upswing so far) and down (ending in a downswing so far), both starting at 1 (a single element is trivially both).  
>   
> Updating the counters: on an increase, up becomes down+1 (extending the best downswing-ending sequence with this new upswing); on a decrease, down becomes up+1 symmetrically; on no change, neither updates.  
>   
> The core idea: two running counters, updated in O(1) per element based purely on the direction of change, replace the exponential subsequence search.

Maintain up and down counters, both starting at 1. For each consecutive pair, if increasing, set up = down + 1; if decreasing, set down = up + 1. Return max(up, down) at the end.

---

## 9. Optimized Solution

### Dry run for nums = [1, 7, 4, 9, 2, 5]

| Comparison | Direction | up | down |
|---|---|---|---|
| 1->7 | up | 2 | 1 |
| 7->4 | down | 2 | 3 |
| 4->9 | up | 4 | 3 |
| 9->2 | down | 4 | 5 |
| 2->5 | up | 6 | 5 |

Final answer: max(6,5) = 6.

![](../images/wiggle-subsequence/1785426432341-188082707.png)

*Two running counters, updated based purely on the direction of each consecutive comparison*

**python**

```python
def wiggle_max_length(nums):
    if len(nums) < 2:
        return len(nums)
    up = down = 1
    for i in range(1, len(nums)):
        if nums[i] > nums[i - 1]:
            up = down + 1                    # extend the best downswing-ending sequence
        elif nums[i] < nums[i - 1]:
            down = up + 1                      # extend the best upswing-ending sequence
    return max(up, down)
```

**java**

```java
public class Main {
    static int wiggleMaxLength(int[] nums) {
        if (nums.length < 2) return nums.length;
        int up = 1, down = 1;
        for (int i = 1; i < nums.length; i++) {
            if (nums[i] > nums[i - 1]) up = down + 1;         // extend the best downswing-ending sequence
            else if (nums[i] < nums[i - 1]) down = up + 1;      // extend the best upswing-ending sequence
        }
        return Math.max(up, down);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int wiggleMaxLength(vector<int>& nums) {
    if (nums.size() < 2) return nums.size();
    int up = 1, down = 1;
    for (int i = 1; i < (int)nums.size(); i++) {
        if (nums[i] > nums[i - 1]) up = down + 1;                // extend the best downswing-ending sequence
        else if (nums[i] < nums[i - 1]) down = up + 1;             // extend the best upswing-ending sequence
    }
    return max(up, down);
}
```

### Why This Works

The up and down counters correctly represent the longest wiggle subsequence ending in that direction using only elements seen so far. When a new increase occurs, the best way to extend is from whatever previously ended in a DECREASE (since that correctly continues the alternation), and symmetrically for a decrease extending from a previous increase. Since only the direction of change matters (not any specific values chosen), this local, greedy update at each step correctly builds up the true maximum length without ever needing to consider alternate subsequence choices explicitly.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive subsequence exploration | exponential | O(n) recursion depth | Correct, but far too slow beyond small inputs. |
| Two-counter greedy pass | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Wiggle Subsequence is a clean example of a greedy/DP hybrid: tracking just two running quantities (up-ending and down-ending lengths) fully captures everything needed, since only the DIRECTION of local change ever matters.

### Common Mistakes

- Forgetting the "no change" case (nums[i] == nums[i-1]), which must leave both counters unchanged, not reset them.
- Initializing up and down to 0 instead of 1, forgetting that a single element trivially forms a wiggle subsequence of length 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All elements equal | Returns 1, since no direction change ever occurs. |
| Already strictly alternating throughout | Returns the full array length. |

### Interview Tips

Explicitly stating "up and down track the best sequence ending in that direction, updated purely from the direction of the current comparison" clarifies the DP-like nature of this greedy solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"longest alternating up/down subsequence"**, think: two running counters (up-ending, down-ending lengths), updated based on the direction of each comparison.

### Interview Follow-up Questions

- How would you reconstruct the actual longest wiggle subsequence, not just its length?
- How would you adapt this to require a MINIMUM magnitude of change, not just direction?

### Pattern Connections

- Longest Increasing Subsequence, a related but distinct "longest subsequence satisfying a local condition" problem.
- Any "track two running states based on local direction" greedy/DP problem.

> **Complexity Summary**
> 
> Recursive subsequence exploration costs exponential time; the two-counter greedy pass costs O(n) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** two running counters (up-ending, down-ending lengths), updated in O(1) per element based purely on local direction.
- **Core Idea:** on an increase, up becomes down+1; on a decrease, down becomes up+1; the answer is the max of both at the end.
- **Time:** exponential for recursive subsequence exploration, O(n) for the optimized two-counter pass.
- **Space:** O(n) recursion depth versus O(1) extra.
- **Most Important Observation:** only the direction of each local comparison matters, letting two running counters replace full subsequence enumeration.
- **Interview Difficulty:** an elegant, accessible greedy/DP hybrid problem.
- **One line memory trick:** up = down+1 on increase; down = up+1 on decrease; answer is the max.

---

# Practice in the code editor

## Problem

A wiggle sequence is a sequence where the differences between successive numbers strictly alternate between positive and negative. The first difference (if one exists) may be either positive or negative. A sequence with one element and a sequence with two non-equal elements are trivially wiggle sequences.

- For example, [1, 7, 4, 9, 2, 5] is a wiggle sequence because the differences (6, -3, 5, -7, 3) alternate between positive and negative.
- In contrast, [1, 4, 7, 2, 5] and [1, 7, 4, 5, 5] are not wiggle sequences. The first is not because its first two differences are positive, and the second is not because its last difference is zero.

A subsequence is obtained by deleting some elements (possibly zero) from the original sequence, leaving the remaining elements in their original order.

Given an integer array nums, return the length of the longest wiggle subsequence of nums.

Input format: the first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by single spaces.

Output format: print a single integer, the length of the longest wiggle subsequence.

Follow up: Could you solve this in O(n) time?

## Examples

**Example 1**

```
Input:  nums = [1,7,4,9,2,5]
Output: 6
```

The entire sequence is a wiggle sequence with differences (6, -3, 5, -7, 3).
**Example 2**

```
Input:  nums = [1,2,3,4,5,6,7,8,9]
Output: 2
```

Every difference is positive, so a wiggle subsequence can contain only one rise, for example [1, 9], which has length 2.

## Constraints

- `1 <= nums.length <= 1000`
- `0 <= nums[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Track two counters, up and down, both starting at 1.

</details>

<details><summary>Hint 2</summary>

On an increase, set up = down + 1; on a decrease, set down = up + 1.

</details>

<details><summary>Hint 3</summary>

The answer is the maximum of up and down at the end.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the length.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the length.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the length.

```

## Sample test cases

**Test 1**

Input:

```
6
1 7 4 9 2 5
```

Expected output:

```
6
```

