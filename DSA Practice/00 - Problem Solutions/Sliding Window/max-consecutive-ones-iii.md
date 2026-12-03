# Max Consecutive Ones III

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: re-walking from every start versus a single coordinated variable-size sliding window tracking a zero-count budget.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-consecutive-ones-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/max-consecutive-ones-iii

## 1. Problem Statement

Given a binary array **nums** and an integer **k**, you may flip at most k zeros to ones. Return the maximum number of consecutive ones (1s) achievable after doing so.

![](../images/max-consecutive-ones-iii/1785007736284-38119542.png)

*Grow the window, spending up to k flips on zeros inside it*

| Aspect | Detail |
|---|---|
| Input | A binary array nums, and an integer k (the maximum number of zeros allowed to flip to ones) |
| Output | The length of the longest run of consecutive 1s achievable after flipping at most k zeros |
| Goal | Find this in a single pass, without physically flipping bits or checking every possible stretch independently |
| Constraints | 1 <= nums.length <= 10^5; nums[i] is 0 or 1; 0 <= k <= nums.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST contiguous stretch meeting a condition | A variable-size sliding window, growing and shrinking as needed |
| The condition is "at most k zeros allowed inside the window" | Track a running count of zeros in the window, shrinking whenever it exceeds k |
| "Flip at most k zeros" is really "tolerate at most k zeros without actually flipping them" | No array mutation is needed at all, only a zero counter |

---

## 3. Understand the Problem

Given a binary array nums and an integer k, find the length of the longest contiguous stretch that could be made entirely 1s by flipping at most k of its zeros.

> **Analogy: Flip Tokens for Zeros**
> 
> Like being handed k flip tokens, and walking through a row of coin flips (0 = tails, 1 = heads), spending one token to mentally treat a tails as heads. The longest stretch walkable before running out of tokens, without ever unspending one, is the answer.

![](../images/max-consecutive-ones-iii/1785007738654-304547272.png)

*Spend a flip token on every zero entering the window, refund one when a zero leaves*

---

## 4. Understand with Examples

### Example: nums = [1,1,1,0,0,0,1,1,1,1,0], k = 2

| Step | Result | Why |
|---|---|---|
| The window at indices 4-9: [0,0,1,1,1,1] | Contains exactly 2 zeros (indices 4 and 5) | Flipping both zeros makes all 6 positions 1s, matching the flip budget of k=2 |
| Answer | 6 | This is the longest stretch containing at most 2 zeros |

### Example: nums = [0,0,1,1,0,0,1,1,1,0,1,1,0,0,0,1,1,1,1], k = 3

| Step | Result | Why |
|---|---|---|
| The window at indices 2-11: [1,1,0,0,1,1,1,0,1,1] | Contains exactly 3 zeros (indices 4, 5, and 9) | Flipping all 3 zeros makes all 10 positions 1s, matching the flip budget of k=3 |
| Answer | 10 | This is the longest stretch containing at most 3 zeros |

### Edge case: k = 0

When no flips are allowed at all, the answer is simply the length of the longest existing run of 1s, since the zero-count budget of the window can never exceed 0.

---

## 5. How Should We Think?

Before physically trying every possible flip combination, notice that flipping a zero doesn't need to actually happen. Tracking how many zeros currently sit inside a candidate window is enough.

> 💡 **Building the Intuition**
> 
> Observation 1: "Flip at most k zeros" is equivalent to "tolerate at most k zeros in the window without flipping them at all", since the flipped window's length is identical either way.  
>   
> Observation 2: This turns the problem into finding the longest window containing at most k zeros, the exact same shape as Longest Repeating Character Replacement's "at most k replacements" and Fruit Into Baskets's "at most k distinct types".  
>   
> Observation 3: Grow a window from the right, incrementing a zero counter whenever a zero enters. Whenever that counter exceeds k, shrink from the left (decrementing the counter whenever a zero leaves) until it's back to at most k.  
>   
> Observation 4: Track the maximum window length seen throughout this single coordinated pass.  
>   
> Recognizing "at most k of a certain kind of element" as a reusable variable-size sliding window shape immediately suggests tracking a single running counter, rather than simulating actual flips.

This is a direct instance of the "at most k tolerance" variable-size sliding window pattern, with zeros as the tolerated element.

---

## 6. Brute Force Solution

For every possible starting index, walk forward, counting zeros, stopping the moment the zero count would exceed k.

### Step by step algorithm

- For every possible starting index, walk forward one element at a time, counting zeros encountered so far.
- Stop extending the moment the zero count would exceed k, and record the length of the stretch collected so far.

**python**

```python
def longest_ones(nums, k):
    n = len(nums)
    best = 0
    for start in range(n):
        zeros = 0
        end = start
        while end < n:
            if nums[end] == 0:
                zeros += 1
            if zeros > k:
                break                                                        # this window needs more flips than allowed, stop extending
            end += 1
        best = max(best, end - start)
    return best


if __name__ == "__main__":
    print(longest_ones([1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int longestOnes(int[] nums, int k) {
        int n = nums.length;
        int best = 0;
        for (int start = 0; start < n; start++) {
            int zeros = 0;
            int end = start;
            while (end < n) {
                if (nums[end] == 0) zeros++;
                if (zeros > k) break;                                             // this window needs more flips than allowed, stop extending
                end++;
            }
            best = Math.max(best, end - start);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestOnes(new int[]{1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestOnes(vector<int>& nums, int k) {
    int n = (int)nums.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        int zeros = 0;
        int end = start;
        while (end < n) {
            if (nums[end] == 0) zeros++;
            if (zeros > k) break;                                               // this window needs more flips than allowed, stop extending
            end++;
        }
        best = max(best, end - start);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0};
    cout << longestOnes(nums, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh zero counter is used for every starting position, since each independent walk needs to track its own zero budget.
- The inner walk breaks immediately once the zero count exceeds k, since continuing further from this same start could never help.
- best only ever increases, tracking the single longest qualifying stretch found across every starting position.

---

## 7. Analyze the Brute Force

Every possible starting position is checked directly, walking forward until the zero budget is exceeded, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can walk forward up to n elements.  
> **Space:** O(1) extra.

**Limitation:** restarting the zero count from scratch at every new starting position ignores that a single coordinated sliding window, sharing the same running zero counter, can answer the same question in one linear pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats every starting index independently, discarding useful information between them. Instead, grow a single window from the right, incrementing a zero counter whenever a zero enters. Whenever the counter exceeds k, shrink from the left, decrementing the counter whenever a zero leaves, until it's back within budget. Since the left pointer only ever moves forward and never resets, the entire process runs in a single linear pass.

Maintain a window with a left and right boundary, along with a running count of zeros in the window. Grow the window by advancing right. Whenever the zero count exceeds k, shrink from the left until it's at most k again. Track the maximum window length seen throughout.

---

## 9. Optimized Solution

Grow the window from the right, shrinking from the left only when the zero count exceeds k.

### Dry run for nums = [1,1,1,0,0,0,1,1,1,1,0], k = 2

| right | Value | zeros | Action | Window | Best length so far |
|---|---|---|---|---|---|
| 0-2 | 1,1,1 | 0 | Fits (0 zeros), window grows | [0,2] | 3 |
| 3 | 0 | 1 | Fits (1 zero <= k), window grows | [0,3] | 4 |
| 4 | 0 | 2 | Fits (2 zeros <= k), window grows | [0,4] | 5 |
| 5 | 0 | 3 (before shrink) | 3 zeros exceeds k=2; shrink from the left, removing indices 0,1,2 (ones, no effect) then index 3 (a zero, zeros drops back to 2) | [4,5] | 5 |
| 6-9 | 1,1,1,1 | 2 | Fits (2 zeros, unchanged), window grows | [4,9] | 6 |
| 10 | 0 | 3 (before shrink) | 3 zeros exceeds k=2; shrink from the left, removing index 4 (a zero, zeros drops back to 2) | [5,10] | 6 |

**python**

```python
def longest_ones(nums, k):
    left = 0
    zeros = 0
    best = 0
    for right in range(len(nums)):
        if nums[right] == 0:
            zeros += 1                                                      # spend one flip token on this zero
        while zeros > k:
            if nums[left] == 0:
                zeros -= 1                                                   # refund a flip token as this zero leaves
            left += 1
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(longest_ones([1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int longestOnes(int[] nums, int k) {
        int left = 0;
        int zeros = 0;
        int best = 0;
        for (int right = 0; right < nums.length; right++) {
            if (nums[right] == 0) zeros++;                                        // spend one flip token on this zero
            while (zeros > k) {
                if (nums[left] == 0) zeros--;                                      // refund a flip token as this zero leaves
                left++;
            }
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestOnes(new int[]{1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0}, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestOnes(vector<int>& nums, int k) {
    int left = 0;
    int zeros = 0;
    int best = 0;
    for (int right = 0; right < (int)nums.size(); right++) {
        if (nums[right] == 0) zeros++;                                          // spend one flip token on this zero
        while (zeros > k) {
            if (nums[left] == 0) zeros--;                                        // refund a flip token as this zero leaves
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0};
    cout << longestOnes(nums, 2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since left and right each advance forward at most n times total across the whole pass.  
> **Space:** O(1) extra.

### Why This Works

The zero counter tracks exactly how many zeros currently fall within the window. It exceeding k means more flips would be needed than allowed, and shrinking from the left (decrementing the counter whenever the removed element is a zero) restores the window to a valid, at-most-k-zeros state.

| Case | What happens |
|---|---|
| Window has at most k zeros | Keep growing the window by advancing right |
| Window has more than k zeros | Shrink from the left until the zero count is at most k again |

### Code walkthrough

- The zero counter is updated every time an element enters the window (on growth) or leaves it (on shrink), always reflecting the window's current zero total.
- The shrink is a while loop, since more than one element might need to be removed from the left before the zero count drops back to at most k.
- best is updated after any needed shrinking, always reflecting a currently-valid window's true length.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk from every start) | O(n squared) | O(1) extra | Each starting position independently re-walks, discarding shared work |
| Optimized (variable-size sliding window) | O(n) | O(1) extra | A single coordinated pass; left and right pointers each move forward at most n times total |

---

## 11. Key Takeaways

This problem is a direct instance of the "at most k tolerance" variable-size sliding window pattern, recognizing that flipping never needs to actually happen, only counting.

### Common mistakes

- Trying to actually simulate or track which specific zeros get flipped, when only a running zero count is ever needed.
- Shrinking the window by only one position instead of using a while loop, which can leave the zero count still over budget if multiple zeros needed removing.
- Forgetting that best should be measured after any needed shrinking, on the now-valid window.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k = 0 | The answer is the longest existing run of consecutive 1s, since no zeros can ever be tolerated |
| k >= total number of zeros in nums | The entire array qualifies, since every zero can be flipped |
| nums is all zeros | The answer equals min(k, nums.length), since only k of the zeros can be tolerated at once |

### Interview tips

- State explicitly that "flip at most k zeros" is equivalent to "tolerate at most k zeros without flipping", since this reframing is the key insight that unlocks the sliding window.

> **If The Interviewer Says This, Think This**
> 
> "Flip/change/replace at most k elements to maximize a contiguous run" points toward a variable-size sliding window tracking a single running counter of the tolerated element, shrinking whenever that counter exceeds k.

### Interview Follow-up Questions

- How would you also report the actual indices to flip, not just the length? Track the window bounds (left, right) at the moment best is updated, and scan that window for its zero positions afterward.
- How does this compare to Longest Repeating Character Replacement? Both track "at most k of a tolerated condition" in a variable-size window; this problem's tolerated condition (being a zero) is fixed, while that problem's condition (not matching the most frequent letter) changes as the window's contents change.
- What if flips could also turn a 1 into a 0? That reframes the problem entirely, since it would no longer be a single-direction "tolerate up to k of one value" question.

### Pattern Connections

- A direct instance of the "at most k tolerance" technique shared with Longest Repeating Character Replacement and Fruit Into Baskets, just with a fixed tolerated value (zero) instead of a frequency-based one.
- Shares its variable-size sliding window shape with Minimum Size Subarray Sum, just with a different growth/shrink condition.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (variable-size sliding window): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window with a running zero counter, the "at most k tolerance" pattern
- **Core Idea:** Grow the window until the zero count exceeds k, then shrink from the left until it's back within budget
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Flipping a zero never needs to actually happen, only counting how many zeros currently sit in the window
- **Interview Difficulty:** Medium
- **One-line memory trick:** Track zeros in the window, shrink when zeros exceed k

---

# Practice in the code editor

## Problem

Given a binary array nums and an integer k, return the maximum number of consecutive 1's in the array if you can flip at most k 0's.

Flipping a 0 turns it into a 1. You choose which zeros to flip, and you may flip fewer than k of them (including none). After the flips, the answer is the length of the longest contiguous block of 1's. Equivalently, it is the length of the longest subarray that contains at most k zeros.

If k is 0, no flip is allowed and the answer is simply the longest run of 1's already in the array. If k is at least the number of zeros, the whole array can be made of 1's.

Input format: The first line contains two integers n and k. The second line contains the n values of nums (each 0 or 1) separated by spaces.

Output format: Print a single integer, the maximum number of consecutive 1's.

## Examples

**Example 1**

```
Input:  nums = [1,1,1,0,0,0,1,1,1,1,0], k = 2
Output: 6
```

Flip the zeros at indices 5 and 10 to get [1,1,1,0,0,1,1,1,1,1,1]. Indices 5 to 10 are now all 1s, a run of length 6. No window with at most 2 zeros is longer.
**Example 2**

```
Input:  nums = [0,0,1,1,0,0,1,1,1,0,1,1,0,0,0,1,1,1,1], k = 3
Output: 10
```

Flip the zeros at indices 4, 5 and 9. Then indices 2 to 11 are all 1s, a run of length 10.

## Constraints

- `1 <= nums.length <= 10^5`
- `nums[i] is either 0 or 1`
- `0 <= k <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Flipping a zero never needs to actually happen; only count how many zeros currently sit inside a candidate window.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right, incrementing a zero counter whenever a zero enters it.

</details>

<details><summary>Hint 3</summary>

Whenever the zero counter exceeds k, shrink from the left until it's back within budget.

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
    // Print the maximum number of consecutive 1s achievable after
    // flipping at most k zeros to ones.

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
        // Print the maximum number of consecutive 1s achievable after
        // flipping at most k zeros to ones.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum number of consecutive 1s achievable after
    # flipping at most k zeros to ones.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum number of consecutive 1s achievable after
// flipping at most k zeros to ones.

```

## Sample test cases

**Test 1**

Input:

```
11 2
1 1 1 0 0 0 1 1 1 1 0
```

Expected output:

```
6
```
**Test 2**

Input:

```
19 3
0 0 1 1 0 0 1 1 1 0 1 1 0 0 0 1 1 1 1
```

Expected output:

```
10
```

