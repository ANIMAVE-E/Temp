# Max Consecutive Ones

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: arrays, sliding-window · Category: Sliding Window

> Checking the run length from every starting position versus a single pass with a reset running counter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-consecutive-ones  
Code editor: https://algorithmxlr8.io/solve-dsa/max-consecutive-ones

## 1. Problem Statement

**Problem Summary:** Given a binary array nums, containing only 0 and 1, return the maximum number of consecutive 1s in the array.

![](../images/max-consecutive-ones/1786177438099-40571343.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array containing only the values 0 and 1. |
| Output | An integer, the length of the longest run of consecutive 1s. |
| Constraint | If there is no 1 anywhere in the array, the answer is simply 0. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Single pass counting, tracking a running streak length that resets whenever the streak is broken. |
| Difficulty | Beginner |
| Tags | Arrays, Sliding Window |
| Interview Focus | Recognising that the array only needs to be scanned once, maintaining a running count of the current streak of 1s. |

---

## 3. Understand the Problem

This problem asks for the longest unbroken run of 1s anywhere in the array, which can be found by walking through once and tracking how long the current run has been.

> **Imagine a season of games recorded as a sequence of wins and losses, where a win is marked 1 and a loss is marked 0. Finding the longest winning streak means walking through the season once, counting consecutive wins, and resetting that count back to zero the moment a loss appears, while always remembering the best streak seen so far.**
> 
> Analogy: Finding The Longest Winning Streak In A Season Of Games

![](../images/max-consecutive-ones/1786177438749-822629405.png)

*The longest run of consecutive 1s here has length 3, appearing after the single 0*

---

## 4. Understand with Examples

### Example: nums equal to 1, 1, 0, 1, 1, 1

| Step | Result |
|---|---|
| First run of 1s has length 2 | best so far 2 |
| A 0 resets the count |
| Second run of 1s has length 3 | best updates to 3 |
| Answer | 3 |

### Example: nums equal to 1, 0, 1, 1, 0, 1

| Step | Result |
|---|---|
| Longest run found is length 2 | the pair of 1s in the middle |
| Answer | 2 |

### Edge case: an array of all 0s

With no 1 anywhere in the array, the longest run of consecutive 1s has length 0, so the answer is simply 0.

---

## 5. How Should We Think?

This is one of the simplest single pass counting problems, needing only a running counter and a variable tracking the best value seen so far.

> 💡 **How Should We Think?**
> 
> Observation 1: Walking through the array from left to right, a running counter can track how many consecutive 1s have been seen so far without interruption.  
>   
> Observation 2: Every time a 1 is seen, the running counter increases by one, and the best answer so far should be updated if this new running count is larger.  
>   
> Observation 3: The moment a 0 is seen, the current streak is broken, so the running counter must reset back to 0, ready to start counting a brand new streak from the next position onward.  
>   
> Observation 4: By the end of a single pass through the array, the best value tracked throughout correctly reflects the longest streak of consecutive 1s found anywhere.

![](../images/max-consecutive-ones/1786177439449-401453345.png)

*A single pass tracks the current run length, resetting it whenever a 0 breaks the streak*

A single running counter, reset on every 0 and compared against the best seen so far on every 1, is all that is needed to solve this in one pass.

---

## 6. Brute Force Solution

For every possible starting position in the array, count how far the consecutive run of 1s extends from there, and keep the longest run found.

### Step by step algorithm

- For each starting index, count forward as long as the values remain 1.
- Record the length of this run.
- Keep the longest run length found across every starting index.

![](../images/max-consecutive-ones/1786177440152-203817070.png)

*Brute force, check the run length starting from every single position in the array*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMaxConsecutiveOnes(vector<int>& nums) {
    int n = (int)nums.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        int length = 0;
        int i = start;
        while (i < n && nums[i] == 1) {         // recounts overlapping runs from every start
            length++;
            i++;
        }
        best = max(best, length);
    }
    return best;
}

int main() {
    vector<int> nums = {1, 1, 0, 1, 1, 1};
    cout << findMaxConsecutiveOnes(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int findMaxConsecutiveOnes(int[] nums) {
        int n = nums.length;
        int best = 0;
        for (int start = 0; start < n; start++) {
            int length = 0;
            int i = start;
            while (i < n && nums[i] == 1) {          // recounts overlapping runs from every start
                length++;
                i++;
            }
            best = Math.max(best, length);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findMaxConsecutiveOnes(new int[]{1, 1, 0, 1, 1, 1}));
    }
}
```

**python**

```python
def find_max_consecutive_ones(nums):
    n = len(nums)
    best = 0
    for start in range(n):
        length = 0
        i = start
        while i < n and nums[i] == 1:          # recounts overlapping runs from every start
            length += 1
            i += 1
        best = max(best, length)
    return best


if __name__ == "__main__":
    print(find_max_consecutive_ones([1, 1, 0, 1, 1, 1]))
```

### Why the code is written this way

- Every possible starting position is tried, guaranteeing the true longest run is found somewhere among them.
- The inner counting loop stops as soon as a 0 is reached, correctly measuring the run length from each specific start.

---

## 7. Analyze the Brute Force

This correctly finds the longest run, since every possible starting position for a run is checked.

> **Note**
> 
> **Time:** O of n squared in the worst case, such as an array of all 1s, since every starting position recounts an overlapping run.  
> **Space:** O(1), only a couple of counters are used.

**Limitation:** nearby starting positions end up recounting almost the exact same run of 1s repeatedly, which is unnecessary given the array only needs to be understood once from left to right.

---

## 8. Optimize the Solution

> 💡 **Why A Single Pass Counter Is All That Is Needed**
> 
> Why counting from every start is wasteful: once the run length starting at some position is known, starting the count over again just one position later throws away almost all of that already known information.  
>   
> What changes: walk through the array exactly once, keeping a single running counter for the current streak of 1s, resetting it to 0 immediately on a 0, and updating a running best value whenever the current streak grows.

Initialize a running counter and a best value, both at 0. Walk through the array once. On a 1, increase the running counter by one and update the best value if the running counter is now larger. On a 0, reset the running counter back to 0.

---

## 9. Optimized Solution

Each element of the array is looked at exactly once, with a simple constant time update performed at each step.

### Dry run for nums equal to 1, 1, 0, 1, 1, 1

| Value | Running Counter | Best So Far |
|---|---|---|
| 1 | 1 | 1 |
| 1 | 2 | 2 |
| 0 | 0 | 2 |
| 1 | 1 | 2 |
| 1 | 2 | 2 |
| 1 | 3 | 3 |

![](../images/max-consecutive-ones/1786177440852-468299049.png)

*The current run grows with each 1 and resets immediately on a 0, updating the best as it goes*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMaxConsecutiveOnes(vector<int>& nums) {
    int current = 0, best = 0;
    for (int val : nums) {
        if (val == 1) {
            current++;
            best = max(best, current);
        } else {
            current = 0;              // the streak is broken here
        }
    }
    return best;
}

int main() {
    vector<int> nums = {1, 1, 0, 1, 1, 1};
    cout << findMaxConsecutiveOnes(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int findMaxConsecutiveOnes(int[] nums) {
        int current = 0, best = 0;
        for (int val : nums) {
            if (val == 1) {
                current++;
                best = Math.max(best, current);
            } else {
                current = 0;               // the streak is broken here
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findMaxConsecutiveOnes(new int[]{1, 1, 0, 1, 1, 1}));
    }
}
```

**python**

```python
def find_max_consecutive_ones(nums):
    current = 0
    best = 0
    for val in nums:
        if val == 1:
            current += 1
            best = max(best, current)
        else:
            current = 0              # the streak is broken here
    return best


if __name__ == "__main__":
    print(find_max_consecutive_ones([1, 1, 0, 1, 1, 1]))
```

### Why This Works

The running counter always accurately reflects the length of the streak of 1s ending at the current position, since it grows by exactly one for every consecutive 1 and resets completely the instant a 0 breaks that streak. Comparing it against the best value at every step, rather than only at the end, guarantees the longest streak anywhere in the array is correctly captured, even if the array ends in the middle of its longest run.

> **Note**
> 
> **Time:** O(n), a single pass through the array.  
> **Space:** O(1), only two counters are used.

---

## 10. Complexity Comparison

![](../images/max-consecutive-ones/1786177441551-189410979.png)

*A single pass avoids recounting the same stretch of 1s from multiple different starting positions*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every starting position | O of n squared worst case | O(1) | Correct but wastes effort recounting overlapping runs. |
| Single pass running counter | O(n) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a gentle, foundational introduction to single pass counting with a reset condition, a pattern that appears constantly in slightly more complex forms across many array problems.

### Common Mistakes

- Forgetting to compare against the best value on every single 1, instead only checking at the very end, which could miss the true longest streak if it does not happen to be the very last one.
- Forgetting to reset the running counter back to 0 immediately when a 0 is encountered.
- Overcomplicating the solution with extra data structures, when a couple of simple counters are entirely sufficient.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All 0s | The answer is 0, there is no run of 1s at all. |
| All 1s | The answer equals the full length of the array. |
| A single element array | The answer is 1 if that element is 1, otherwise 0. |

### Interview Tips

Even though this is a simple problem, clearly stating the single pass approach and its constant space usage upfront shows a clean, direct grasp of the underlying counting pattern.

> **Note**
> 
> If the interviewer asks **"how would this change if you could flip at most one 0 to a 1"**, think: this becomes a sliding window problem, tracking a window that contains at most one 0, growing and shrinking it as the array is scanned, a natural and common follow up extension.

### Interview Follow-up Questions

- How would you solve this if you were allowed to flip at most one 0 to extend the streak?
- How would you solve this if you were allowed to flip at most k 0s?
- Can you also return the starting and ending indices of the longest streak, not just its length?

### Pattern Connections

- Max Consecutive Ones II and III, direct extensions allowing one or k flips respectively, using a sliding window instead of a simple reset.
- Any problem asking for the longest run or streak satisfying a simple condition, where a single pass with a reset counter is usually the natural starting point.

> **Note**
> 
> Brute force: O of n squared time, O(1) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** single pass counting, tracking a running streak that resets whenever it is broken.
- **Core Idea:** grow a running counter on every 1, reset it to 0 on every 0, and track the best value seen throughout the scan.
- **Time:** O of n squared for the brute force, O(n) for the optimized version.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** comparing against the best value on every single 1, not just at the end, is what correctly captures the true longest streak.
- **Interview Difficulty:** easy, a strong foundational example of single pass array scanning.
- **One line memory trick:** grow the streak on a 1, reset it on a 0, track the best throughout.

---

# Practice in the code editor

## Problem

Given a binary array nums, return the maximum number of consecutive 1's in the array.

A run of consecutive 1's is a contiguous block of positions that all hold the value 1. Any 0 ends the current run. If the array contains no 1 at all, the answer is 0. If the whole array is made of 1's, the answer is its length.

For example, in [1,1,0,1,1,1] there are two runs of 1's, of lengths 2 and 3, so the answer is 3.

Input format: The first line contains the integer n. The second line contains the n values of nums (each 0 or 1) separated by spaces.

Output format: Print a single integer, the length of the longest run of 1's.

## Examples

**Example 1**

```
Input:  nums = [1,1,0,1,1,1]
Output: 3
```

The first two digits and the last three digits are consecutive 1s. The maximum number of consecutive 1s is 3.
**Example 2**

```
Input:  nums = [1,0,1,1,0,1]
Output: 2
```

The runs of 1s have lengths 1, 2 and 1. The longest is the two 1s in the middle.
**Example 3**

```
Input:  nums = [0,0,0]
Output: 0
```

There is no 1 in the array, so the answer is 0.

## Constraints

- `1 <= nums.length <= 10^5`
- `nums[i] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Keep a running count of the current streak of 1s.

</details>

<details><summary>Hint 2</summary>

Reset the count to 0 when you see a 0.

</details>

<details><summary>Hint 3</summary>

Track the largest streak seen.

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
6
1 1 0 1 1 1
```

Expected output:

```
3
```

