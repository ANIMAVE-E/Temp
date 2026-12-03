# Minimum Value to Get Positive Step by Step Sum

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: prefix-sum · Category: Prefix Sum

> Find the minimum positive startValue by simulating candidates one at a time in brute force, then optimize to a single pass that tracks the running sum and its minimum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-value-to-get-positive-step-by-step-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-value-to-get-positive-step-by-step-sum

## 1. Problem Statement

You are given an array of integers nums and you begin with a positive integer startValue. Walking through nums from left to right, you keep a running total that starts at startValue and add each element to it in turn. This running total is called the step by step sum. Your task is to find the smallest positive startValue such that this step by step sum never drops below 1 at any point during the scan.

![](../images/minimum-value-to-get-positive-step-by-step-sum/1784991039518-573586963.png)

*Scan nums once, track the running sum and its minimum, then recover startValue*

| Aspect | Detail |
|---|---|
| Input | An integer array nums, which can contain negative numbers |
| Output | The minimum positive integer startValue that keeps every step by step sum at least 1 |
| Goal | Guarantee the running total startValue + prefix sum of nums never falls below 1 at any prefix |
| Constraints | 1 <= nums.length <= 100, -100 <= nums[i] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| We repeatedly need the sum of a prefix of the array as we scan left to right | Prefix sum: keep a running total instead of recomputing sums from scratch |
| We care about the single worst (most negative) point the running total ever reaches | Track a running minimum alongside the running sum in the same pass |
| We need one starting value that satisfies a condition across every prefix, not just the final total | Reduce the whole array to one number, the minimum prefix sum, then solve algebraically for startValue |

---

## 3. Understand the Problem

Restated simply: nums describes a sequence of changes applied one after another to a running total that begins at startValue. After every single change, that running total must still be at least 1. We are free to choose startValue, and we want the smallest positive number that makes this true for the whole array.

> **Think of it as a bank balance**
> 
> Imagine nums as a sequence of daily transactions on a bank account, deposits and withdrawals applied from left to right. startValue is the opening balance you choose to deposit before day one. The bank rule is simple: the balance can never drop to zero or below on any day. To find the smallest safe opening balance, you only need to know how low the balance would have gone if you had opened the account with 0, then add just enough cushion so that worst day still reads 1.

![](../images/minimum-value-to-get-positive-step-by-step-sum/1784991043577-7018380.png)

*The lowest point the balance would reach sets the exact cushion needed*

---

## 4. Understand with Examples

### Example 1

nums = [-3, 2, -3, 4, 2]

| Step | nums[i] | Running Sum (starts at 0) | Why |
|---|---|---|---|
| 1 | -3 | -3 | The running sum immediately drops to -3, an early candidate for the lowest point |
| 2 | 2 | -1 | Adding 2 partially recovers the sum, but it is still negative |
| 3 | -3 | -4 | This is the lowest point the running sum reaches in the whole array |
| 4 | 4 | 0 | The big positive jump brings the sum back up to 0 |
| 5 | 2 | 2 | The running sum ends positive at 2 |

The minimum running sum, including the initial 0 before any element, is -4. So startValue = 1 - (-4) = 5, which matches the expected output.

### Example 2

nums = [1, 2]

| Step | nums[i] | Running Sum (starts at 0) | Why |
|---|---|---|---|
| 1 | 1 | 1 | The running sum is already positive after the very first element |
| 2 | 2 | 3 | The running sum keeps climbing and never dips below 0 |

The minimum running sum, including the initial 0, stays at 0 since the array never pulls the sum negative. So startValue = 1 - 0 = 1, matching the expected output.

### Example 3

nums = [1, -2, -3]

| Step | nums[i] | Running Sum (starts at 0) | Why |
|---|---|---|---|
| 1 | 1 | 1 | The running sum starts out positive |
| 2 | -2 | -1 | The running sum turns negative here |
| 3 | -3 | -4 | The running sum reaches its lowest point at -4 |

The minimum running sum, including the initial 0, is -4. So startValue = 1 - (-4) = 5, matching the expected output.

### Edge case: nums never dips below its start

nums = [1, 2, 3]

| Step | nums[i] | Running Sum (starts at 0) | Why |
|---|---|---|---|
| 1 | 1 | 1 | The running sum is already positive |
| 2 | 2 | 3 | The running sum keeps increasing |
| 3 | 3 | 6 | The running sum stays comfortably positive throughout |

The minimum running sum, including the initial 0, never leaves 0 because nums never pulls it negative. So startValue = 1 - 0 = 1, confirming that whenever nums never dips into negative territory, the answer is simply the smallest positive integer, 1.

---

## 5. How Should We Think?

Before jumping to code, it helps to separate the two things being added together at every step: the fixed shape of nums, and the constant startValue we are trying to choose. That separation is the entire key to this problem.

> 💡 **Building the Intuition**
> 
> Observation 1: If we just simulate the step by step sum starting from a guessed startValue, we would guess a number, run through the whole array, check whether it ever drops below 1, and if it does, increase the guess and repeat the whole scan again. That is a lot of repeated work for a question that should have one direct answer.  
>   
> Observation 2: Notice that startValue is added to the same running sum at every single step. So the step by step sum at step i is always startValue plus the plain sum of the first i elements of nums. The only thing that changes across steps is that plain prefix sum, never startValue itself.  
>   
> Observation 3: Since startValue is a constant added everywhere, the step by step sum is smallest exactly where the plain prefix sum of nums alone, starting from 0, is smallest. Find that one minimum prefix sum value in a single left to right scan, and the worst case for the entire array has been captured.  
>   
> Observation 4: Once the lowest point the plain prefix sum reaches is known, call it minPrefix, we need startValue + minPrefix to be at least 1. Solving for startValue gives startValue = 1 - minPrefix directly, with no repeated guessing required. The whole simulate and check loop collapses into one pass that tracks a running sum and its running minimum.

This is the same shift in thinking that shows up across the prefix sum pattern: instead of repeating a scan for every candidate answer, scan once, record the one summary value that matters, then compute the answer from it directly.

---

## 6. Brute Force Solution

A direct way to solve this is to try candidate values of startValue one at a time, starting from 1, and for each candidate simulate the entire step by step sum across nums. If the running total ever drops below 1 for a candidate, that candidate fails and the search moves to the next larger one. The first candidate for which the running total stays at least 1 the whole way through is the answer.

### Step by step algorithm

- Start testing candidate = 1.
- For the current candidate, set running = candidate.
- Scan nums from left to right, adding each element to running.
- If running ever drops below 1 during the scan, this candidate fails, so increase candidate by 1 and restart the scan from the beginning.
- If the scan completes without running ever dropping below 1, return the current candidate as the answer.

**python**

```python
def min_start_value_brute(nums):
    candidate = 1
    while True:
        running = candidate
        ok = True
        for x in nums:
            running += x
            if running < 1:
                ok = False
                break
        if ok:
            return candidate
        candidate += 1


if __name__ == "__main__":
    nums = [-3, 2, -3, 4, 2]
    result = min_start_value_brute(nums)
    print(result)
```

**java**

```java
import java.util.*;

public class Main {
    public int minStartValueBrute(int[] nums) {
        int candidate = 1;
        while (true) {
            int running = candidate;
            boolean ok = true;
            for (int x : nums) {
                running += x;
                if (running < 1) {
                    ok = false;
                    break;
                }
            }
            if (ok) {
                return candidate;
            }
            candidate++;
        }
    }

    public static void main(String[] args) {
        int[] nums = {-3, 2, -3, 4, 2};
        Main solution = new Main();
        int result = solution.minStartValueBrute(nums);
        System.out.println(result);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minStartValueBrute(vector<int>& nums) {
    int candidate = 1;
    while (true) {
        int running = candidate;
        bool ok = true;
        for (int x : nums) {
            running += x;
            if (running < 1) {
                ok = false;
                break;
            }
        }
        if (ok) {
            return candidate;
        }
        candidate++;
    }
}

int main() {
    vector<int> nums = {-3, 2, -3, 4, 2};
    int result = minStartValueBrute(nums);
    cout << result << endl;
    return 0;
}
```

### Why the code is written this way

- The candidate is increased one at a time and the simulation restarted completely, because a smaller candidate that fails only tells us it is not enough, not exactly how much more is needed.
- Breaking out of the inner loop the moment running drops below 1 avoids wasting time simulating the rest of a candidate that has already failed.
- The search starts at candidate = 1 because the problem requires startValue to be a positive integer.

---

## 7. Analyze the Brute Force

This brute force approach is easy to reason about because it mirrors the problem statement directly: pick a number, check it against the whole array, try the next one if it fails. But that direct simulation is exactly what makes it slow.

> **Time and Space Complexity**
> 
> Time complexity is O(n times answer) in the worst case, since the simulation may be retried once for every candidate value from 1 up to the final answer, and each simulation scans all n elements of nums. Space complexity is O(1) beyond the input array, since only a running total is tracked at a time.

When nums contains a large negative dip, the correct startValue can itself be large, and repeating a full scan of nums for every candidate from 1 up to that value wastes enormous effort recomputing the same running sums again and again.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force wastes effort because it recomputes the entire running sum from scratch for every single candidate, even though the shape of that running sum never actually changes, only the constant startValue added on top of it does.  
>   
> The key insight is to separate the two things being added together: the fixed contribution of nums, and the variable contribution of startValue. Scanning nums exactly once, using a running sum that starts at 0 instead of startValue, reveals the single lowest point that sum ever reaches. Call it minPrefix.  
>   
> Because every step by step sum is just startValue plus that step's plain prefix sum of nums, the entire array can never violate the at least 1 rule as long as startValue + minPrefix is at least 1. That is one inequality, solved once, instead of an entire family of repeated simulations.

This turns an O(n times answer) search into a single O(n) pass followed by one arithmetic step, because the only information that ever mattered from the whole array was its single worst prefix sum.

---

## 9. Optimized Solution

Scan nums once while keeping two running values: runningSum, the plain prefix sum of nums starting from 0, and minPrefix, the smallest value runningSum has taken so far, including the initial 0 before any element is added. After the scan, the answer is 1 - minPrefix.

### Dry run on nums = [-3, 2, -3, 4, 2]

| Step | nums[i] | runningSum | minPrefix so far | Why |
|---|---|---|---|---|
| start | - | 0 | 0 | Both values start at 0, representing the state before any element is added |
| 1 | -3 | -3 | -3 | runningSum drops to -3, lower than the previous minimum of 0, so minPrefix updates |
| 2 | 2 | -1 | -3 | runningSum rises to -1, still higher than -3, so minPrefix is unchanged |
| 3 | -3 | -4 | -4 | runningSum falls to a new low of -4, so minPrefix updates again |
| 4 | 4 | 0 | -4 | runningSum recovers to 0, well above the current minimum |
| 5 | 2 | 2 | -4 | runningSum ends at 2, minPrefix stays at -4 since nothing lower is seen again |

startValue = 1 - minPrefix = 1 - (-4) = 5, matching the expected output.

**python**

```python
def min_start_value(nums):
    running_sum = 0
    min_prefix = 0
    for x in nums:
        running_sum += x
        min_prefix = min(min_prefix, running_sum)
    return 1 - min_prefix


if __name__ == "__main__":
    nums = [-3, 2, -3, 4, 2]
    result = min_start_value(nums)
    print(result)
```

**java**

```java
import java.util.*;

public class Main {
    public int minStartValue(int[] nums) {
        int runningSum = 0;
        int minPrefix = 0;
        for (int x : nums) {
            runningSum += x;
            minPrefix = Math.min(minPrefix, runningSum);
        }
        return 1 - minPrefix;
    }

    public static void main(String[] args) {
        int[] nums = {-3, 2, -3, 4, 2};
        Main solution = new Main();
        int result = solution.minStartValue(nums);
        System.out.println(result);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minStartValue(vector<int>& nums) {
    int runningSum = 0;
    int minPrefix = 0;
    for (int x : nums) {
        runningSum += x;
        minPrefix = min(minPrefix, runningSum);
    }
    return 1 - minPrefix;
}

int main() {
    vector<int> nums = {-3, 2, -3, 4, 2};
    int result = minStartValue(nums);
    cout << result << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> Time complexity is O(n), a single left to right pass over nums. Space complexity is O(1), just two integer variables regardless of input size.

### Why This Works

The step by step sum at any point is always startValue plus the plain prefix sum of nums up to that point, so the entire array satisfies the at least 1 rule exactly when startValue is large enough to cover the single worst (lowest) prefix sum, minPrefix. Solving startValue + minPrefix >= 1 for the smallest positive integer gives startValue = 1 - minPrefix. Since minPrefix is always at most 0 (it starts at 0), this value is guaranteed to be at least 1.

| Case | What Happens |
|---|---|
| minPrefix = 0 (nums never dips below its starting value) | startValue = 1 - 0 = 1, the smallest possible positive value |
| minPrefix is negative | startValue = 1 - minPrefix, exactly enough to cushion the lowest dip |
| minPrefix is very negative (a large dip) | startValue grows correspondingly larger to compensate |

### Code walkthrough

- runningSum starts at 0 and accumulates nums exactly like the step by step sum would, minus the startValue term.
- minPrefix tracks the smallest value runningSum has taken at any point using a single comparison per element.
- The final answer, 1 - minPrefix, is computed once after the loop finishes, with no retrying or re-scanning.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute Force | O(n times answer) | O(1) | Repeats a full scan of nums once for every candidate startValue tried |
| Optimized (Prefix Sum) | O(n) | O(1) | Single pass tracks the running sum and its minimum, then solves for startValue directly |

---

## 11. Key Takeaways

This problem is a clean example of the prefix sum pattern: instead of tracking the whole array at every candidate, track one running total and one running summary value, then solve the rest with simple arithmetic.

### Common mistakes

- Forgetting to include the initial value of 0 in the minimum, which causes an error when nums never goes negative (the answer must still be exactly 1, not 0).
- Confusing the running sum used to find minPrefix with the actual step by step sum that includes startValue, they are different sums.
- Re-simulating with a fresh startValue guess for every candidate instead of realizing one single pass is enough.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| nums contains only positive numbers | minPrefix stays at 0, so the answer is always 1 |
| nums is a single very negative element | minPrefix equals that element, so startValue must offset it exactly |
| nums.length == 1 | The loop runs once; minPrefix is either 0 or nums[0], whichever is smaller |

### Interview tips

- Say out loud that startValue is a constant added to every prefix, so the whole problem reduces to finding one number, the minimum prefix sum.
- Mention the O(n) one-pass solution early rather than describing the brute force in detail, then briefly note why the brute force is slower if asked.
- Double check that the initial minPrefix is set to 0, not to nums[0], since the empty prefix before any elements also has to satisfy the constraint.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer asks you to return the smallest value that keeps a running total non-negative or positive throughout a scan, think prefix sum plus running minimum, then solve directly for the missing starting offset instead of simulating candidates.

### Interview Follow-up Questions

- How would your answer change if the running sum needed to stay at least 0 instead of at least 1?
- Could you solve this if nums was streamed one element at a time instead of given as a full array upfront?
- How would you adapt this approach if you needed the minimum startValue for several different threshold values in one query?

### Pattern Connections

- This is a minimum-prefix-sum variant of the same prefix sum family as Find Pivot Index, both track a running total across the array in one pass.
- It shares its running total mindset with Find the Highest Altitude, where a running sum of gains and losses is scanned to find an extreme value.
- The trick of separating a constant offset from a running total generalizes to many "find the minimum starting condition" style problems.

> **Complexity Summary**
> 
> The optimized one-pass solution runs in O(n) time and O(1) extra space, a single scan that tracks a running sum and its minimum, followed by one arithmetic step to recover startValue.

---

## 12. Final Summary

- **Pattern:** Prefix sum with a running minimum
- **Core Idea:** startValue is a constant offset added to every prefix sum of nums, so only the single lowest prefix sum matters
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The step by step sum's worst case is always startValue plus the minimum prefix sum of nums alone
- **Interview Difficulty:** Easy to Medium, the trick is recognizing the algebraic reduction rather than the coding itself
- **One-line memory trick:** Find the lowest the plain running sum ever falls, then startValue is just 1 minus that

---

# Practice in the code editor

## Problem

Given an array of integers nums, you start with an initial positive value startValue.

In each iteration, you calculate the step by step sum of startValue plus elements in nums (from left to right).

Return the minimum positive value of startValue such that the step by step sum is never less than 1.

The step by step sums are startValue + nums[0], then startValue + nums[0] + nums[1], and so on, up to startValue plus the sum of the whole array. Every one of these sums must be at least 1. In other words, if p is the smallest prefix sum of nums, startValue must satisfy startValue + p >= 1.

startValue itself must also be a positive integer, so the answer is always at least 1, even when every element of nums is positive.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print a single integer: the minimum positive startValue for which every step by step sum is at least 1.

## Examples

**Example 1**

```
Input:  nums = [-3,2,-3,4,2]
Output: 5
```

If startValue = 4, the step by step sums are 4 - 3 = 1, 1 + 2 = 3, 3 - 3 = 0, and 0 is less than 1. With startValue = 5 the sums are 2, 4, 1, 5, 7, which are all at least 1, so 5 is the minimum.
**Example 2**

```
Input:  nums = [1,2]
Output: 1
```

Minimum start value should be positive. With startValue = 1 the sums are 2 and 4, which are never less than 1.
**Example 3**

```
Input:  nums = [1,-2,-3]
Output: 5
```

With startValue = 4 the sums are 5, 3, 0, which fails at the last step. With startValue = 5 the sums are 6, 4, 1, which are all at least 1.

## Constraints

- `1 <= nums.length <= 100`
- `-100 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Think of the step by step sum as startValue plus a running total that only depends on nums. Compute that running total (the prefix sum) after each element, independent of startValue.

</details>

<details><summary>Hint 2</summary>

The step by step sum is never less than 1 exactly when startValue plus every one of those running totals is at least 1. So the value that matters most is the smallest (most negative) running total across all prefixes.

</details>

<details><summary>Hint 3</summary>

If minPrefix is the smallest running total you found, you need startValue + minPrefix >= 1, i.e. startValue >= 1 - minPrefix. Since startValue must also be positive, the answer is max(1, 1 - minPrefix).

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
    // Track the running prefix sum of nums and find the minimum value it ever reaches.
    // Print the minimum positive startValue such that startValue + prefixSum >= 1 always.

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
        // Track the running prefix sum of nums and find the minimum value it ever reaches.
        // Print the minimum positive startValue such that startValue + prefixSum >= 1 always.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Track the running prefix sum of nums and find the minimum value it ever reaches.
    # Print the minimum positive startValue such that startValue + prefixSum >= 1 always.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Track the running prefix sum of nums and find the minimum value it ever reaches.
// Print the minimum positive startValue such that startValue + prefixSum >= 1 always.

```

## Sample test cases

**Test 1**

Input:

```
5
-3 2 -3 4 2
```

Expected output:

```
5
```
**Test 2**

Input:

```
2
1 2
```

Expected output:

```
1
```
**Test 3**

Input:

```
3
1 -2 -3
```

Expected output:

```
5
```

