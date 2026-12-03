# Target Sum

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, dynamic-programming · Category: Dynamic Programming

> Trying every sign combination directly versus counting subsets that sum to an algebraically derived target.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/target-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/target-sum

## 1. Problem Statement

**Problem Summary:** Given an array of non negative integers nums and an integer target, return the number of different ways to assign a plus or minus sign to each number so that the resulting sum equals target.

![](../images/target-sum/1786177022372-182955740.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of non negative integers, and target, an integer. |
| Output | An integer, the count of distinct sign assignments producing a sum equal to target. |
| Constraint | Every number must receive exactly one sign, either plus or minus, no number is skipped. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Subset sum counting, after algebraically transforming the sign assignment problem into finding subsets that sum to a specific computed value. |
| Difficulty | Intermediate |
| Tags | Arrays, Dynamic Programming |
| Interview Focus | Recognising the algebraic transformation that turns plus and minus sign assignment into a subset sum counting problem. |

---

## 3. Understand the Problem

Assigning a sign to every number and summing the result can be reframed as splitting the numbers into two groups, one contributing positively and one negatively, and the difference between these two groups' sums must equal the target.

> **Imagine placing every weight from a set either on the left side or the right side of a balance scale, wanting the scale to tilt by a specific, exact amount in one direction. This is exactly the same as choosing which weights get a positive contribution and which get a negative one, so their difference matches the desired tilt.**
> 
> Analogy: Splitting Weights Onto Two Sides Of A Balance Scale For A Specific Tilt

![](../images/target-sum/1786177023121-940848117.png)

*Each number gets a plus or minus sign, and the resulting signed sum must equal the target*

---

## 4. Understand with Examples

### Example: nums equal to 1, 1, 1, 1, 1, target equal to 3

| Step | Result |
|---|---|
| Several different sign assignments sum to 3 | 5 total valid assignments found |
| Answer | 5 |

### Example: nums equal to 1, target equal to 1

| Step | Result |
|---|---|
| Only assigning plus to the single 1 works | 1 valid assignment |
| Answer | 1 |

### Edge case: target impossible to reach, such as a target larger than the total sum

If the target is larger than the sum of all the numbers even with every sign positive, no assignment can ever reach it, so the answer is 0.

---

## 5. How Should We Think?

Trying every possible combination of signs directly works but grows exponentially. An algebraic transformation turns this into a much more familiar counting problem.

> 💡 **How Should We Think?**
> 
> Observation 1: Split the numbers into a positive group P, receiving a plus sign, and a negative group N, receiving a minus sign. The total sum equals P plus N, and the target equals P minus N.  
>   
> Observation 2: Adding these two equations together gives 2P equals target plus total sum, so P equals target plus total sum, divided by 2, a value that can be computed directly.  
>   
> Observation 3: If this computed P is not a non negative integer, no valid split exists at all, and the answer is immediately 0.  
>   
> Observation 4: Otherwise, the problem becomes counting how many subsets of the original numbers sum to exactly this specific value P, a version of the classic subset sum counting problem.

![](../images/target-sum/1786177023922-501110955.png)

*The sign assignment turns into finding a subset that sums to a specific, directly computable value*

This algebraic transformation turns an exponential sign assignment search into a well known subset sum counting problem, solvable with dynamic programming.

---

## 6. Brute Force Solution

Try every possible combination of plus and minus signs across all the numbers, and count how many of these combinations sum to exactly target.

### Step by step algorithm

- For each number, recursively try assigning it a plus sign and a minus sign.
- Track the running sum as signs are assigned.
- Count one valid way whenever the final running sum, after every number has a sign, equals target.

![](../images/target-sum/1786177024572-856735906.png)

*Brute force, try every possible assignment of signs directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countWays(vector<int>& nums, int index, int currentSum, int target) {
    if (index == (int)nums.size()) {
        return currentSum == target ? 1 : 0;
    }
    int withPlus = countWays(nums, index + 1, currentSum + nums[index], target);
    int withMinus = countWays(nums, index + 1, currentSum - nums[index], target);
    return withPlus + withMinus;              // tries both signs for every number
}

int findTargetSumWays(vector<int>& nums, int target) {
    return countWays(nums, 0, 0, target);
}

int main() {
    vector<int> nums = {1, 1, 1, 1, 1};
    cout << findTargetSumWays(nums, 3) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int countWays(int[] nums, int index, int currentSum, int target) {
        if (index == nums.length) {
            return currentSum == target ? 1 : 0;
        }
        int withPlus = countWays(nums, index + 1, currentSum + nums[index], target);
        int withMinus = countWays(nums, index + 1, currentSum - nums[index], target);
        return withPlus + withMinus;             // tries both signs for every number
    }

    int findTargetSumWays(int[] nums, int target) {
        return countWays(nums, 0, 0, target);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findTargetSumWays(new int[]{1, 1, 1, 1, 1}, 3));
    }
}
```

**python**

```python
def count_ways(nums, index, current_sum, target):
    if index == len(nums):
        return 1 if current_sum == target else 0
    with_plus = count_ways(nums, index + 1, current_sum + nums[index], target)
    with_minus = count_ways(nums, index + 1, current_sum - nums[index], target)
    return with_plus + with_minus          # tries both signs for every number


def find_target_sum_ways(nums, target):
    return count_ways(nums, 0, 0, target)


if __name__ == "__main__":
    print(find_target_sum_ways([1, 1, 1, 1, 1], 3))
```

### Why the code is written this way

- Both possible signs are tried for every number, guaranteeing every possible assignment is eventually counted.
- The running sum is checked only once every number has received a sign, matching exactly how the final sum is defined.

---

## 7. Analyze the Brute Force

This correctly counts every valid sign assignment, since every combination of plus and minus signs is explicitly tried.

> **Note**
> 
> **Time:** O of 2 to the power n, trying both signs for every one of the n numbers.  
> **Space:** O(n), for the recursion depth.

**Limitation:** many different sign assignments reach the same running sum at the same point, and this overlap is never reused, causing repeated work.

---

## 8. Optimize the Solution

> 💡 **Why Counting Subsets Summing To P Is Far Faster**
> 
> Why trying every sign combination is unnecessary: the algebraic transformation shows this is really just counting subsets summing to a specific target value, a problem with a well known, efficient dynamic programming solution.  
>   
> What changes: compute the required positive group sum P directly from target and the total sum, then count how many subsets of the numbers sum to exactly P using a dynamic programming array tracking the number of ways to reach each possible sum.

Compute P as target plus the total sum of nums, divided by 2, checking first that this value is a non negative integer, otherwise return 0. Then use a dynamic programming array where each index represents a sum, tracking how many ways that sum can be reached using the numbers processed so far, updating it for each number similarly to the subset sum counting pattern.

---

## 9. Optimized Solution

The way count array directly tracks how many distinct subsets reach each possible sum, using each number's contribution exactly once.

### Dry run for nums equal to 1, 1, 1, 1, 1, target equal to 3, P equal to 4

| Step | What Happens |
|---|---|
| Compute P | total sum is 5, target plus total is 8, divided by 2 gives P equal to 4 |
| Count subsets of 1, 1, 1, 1, 1 summing to 4 | there are exactly 5 such subsets, choosing any 4 of the five 1s |
| Answer | 5 |

![](../images/target-sum/1786177025238-227087901.png)

*The required positive group sum P is computed directly from the total and the target*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findTargetSumWays(vector<int>& nums, int target) {
    int total = accumulate(nums.begin(), nums.end(), 0);
    if (abs(target) > total || (total + target) % 2 != 0) return 0;
    int P = (total + target) / 2;
    vector<int> ways(P + 1, 0);
    ways[0] = 1;
    for (int num : nums) {
        for (int s = P; s >= num; s--) {
            ways[s] += ways[s - num];       // accumulate ways to reach s by including num
        }
    }
    return ways[P];
}

int main() {
    vector<int> nums = {1, 1, 1, 1, 1};
    cout << findTargetSumWays(nums, 3) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int findTargetSumWays(int[] nums, int target) {
        int total = 0;
        for (int v : nums) total += v;
        if (Math.abs(target) > total || (total + target) % 2 != 0) return 0;
        int P = (total + target) / 2;
        int[] ways = new int[P + 1];
        ways[0] = 1;
        for (int num : nums) {
            for (int s = P; s >= num; s--) {
                ways[s] += ways[s - num];     // accumulate ways to reach s by including num
            }
        }
        return ways[P];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findTargetSumWays(new int[]{1, 1, 1, 1, 1}, 3));
    }
}
```

**python**

```python
def find_target_sum_ways(nums, target):
    total = sum(nums)
    if abs(target) > total or (total + target) % 2 != 0:
        return 0
    p = (total + target) // 2
    ways = [0] * (p + 1)
    ways[0] = 1
    for num in nums:
        for s in range(p, num - 1, -1):
            ways[s] += ways[s - num]        # accumulate ways to reach s by including num
    return ways[p]


if __name__ == "__main__":
    print(find_target_sum_ways([1, 1, 1, 1, 1], 3))
```

### Why This Works

Since P is derived directly from the algebraic relationship between the positive group, the negative group, the total sum, and the target, counting the subsets that sum to exactly P is mathematically equivalent to counting the original sign assignments summing to target. The dynamic programming array correctly accumulates the number of ways to reach each sum by considering, for every number, whether including it extends an already known way to reach a smaller sum.

> **Note**
> 
> **Time:** O of n times P, where P is the computed target subset sum.  
> **Space:** O of P, for the ways array.

---

## 10. Complexity Comparison

![](../images/target-sum/1786177025904-389107169.png)

*Reframing as a subset sum counting problem reuses a well known, efficient dynamic programming pattern*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every sign combination | O of 2 to the power n | O(n) | Correct but exponential, too slow for larger arrays. |
| Subset sum counting after transformation | O of n times P | O of P | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of recognising an algebraic reformulation that turns an unfamiliar looking problem into a well known dynamic programming pattern.

### Common Mistakes

- Forgetting to check that the computed P is a non negative integer before proceeding, which would otherwise cause incorrect array sizing or logic errors.
- Updating the ways array from low to high instead of high to low, which would incorrectly allow the same number to be counted more than once within a single subset.
- Confusing this with Partition Equal Subset Sum, forgetting that here the answer is a count of ways, not just a true or false existence check.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Target larger than the total sum in absolute value | No assignment can ever reach it, the answer is 0. |
| Total sum plus target is odd | P would not be an integer, so the answer is 0. |
| Array containing zeros | Handled correctly, since assigning either sign to a 0 does not change the sum, contributing to the count in both directions. |

### Interview Tips

Walk through the algebraic derivation of P clearly, step by step, since interviewers specifically want to see this transformation reasoned out, not just recalled from memory.

> **Note**
> 
> If the interviewer asks **"why check target's absolute value against the total sum"**, think: the largest possible sum is achieved by making every number positive, and the smallest by making every number negative, so any target outside that range is impossible to reach.

### Interview Follow-up Questions

- How would you also return one example valid sign assignment, not just the count?
- How does this relate to Partition Equal Subset Sum, and can you derive one from the other?
- What changes if the numbers could already be negative in the input?

### Pattern Connections

- Partition Equal Subset Sum, the direct existence check version of this same subset sum counting idea.
- Coin Change II, which counts the number of ways to reach a sum, but allows reusing each coin multiple times, unlike here.

> **Note**
> 
> Brute force: O of 2 to the power n time, O(n) space. Optimized: O of n times P time, O of P space.

---

## 12. Final Summary

- **Pattern:** subset sum counting, after algebraically transforming the sign assignment problem into a target sum search.
- **Core Idea:** splitting numbers into positive and negative groups reduces to counting subsets summing to a specific, directly computable value P.
- **Time:** O of 2 to the power n for the brute force, O of n times P for the optimized version.
- **Space:** O(n) for the brute force, O of P for the optimized version.
- **Most Important Observation:** the required positive group sum P can be computed directly from the total sum and the target, no search needed for that part.
- **Interview Difficulty:** medium, the algebraic transformation is the key insight that unlocks the efficient solution.
- **One line memory trick:** P equals target plus total sum, divided by two, then count subsets summing to P.

---

# Practice in the code editor

## Problem

You are given an integer array nums and an integer target.

You want to build an expression out of nums by adding one of the symbols '+' and '-' before each integer in nums and then concatenate all the integers.
- For example, if nums = [2, 1], you can add a '+' before 2 and a '-' before 1 and concatenate them to build the expression "+2-1".

Return the number of different expressions that you can build, which evaluates to target.

Every element must get exactly one sign and the order of the elements does not change. Two expressions are different if at least one position has a different sign, even if the values are equal, so a 0 in nums doubles the count because +0 and -0 give the same value.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by spaces. The third line contains the integer target.

Output format: Print a single integer, the number of expressions that evaluate to target.

## Examples

**Example 1**

```
Input:  nums = [1,1,1,1,1], target = 3
Output: 5
```

There are 5 ways to assign symbols to make the sum of nums be target 3: -1 + 1 + 1 + 1 + 1 = 3, +1 - 1 + 1 + 1 + 1 = 3, +1 + 1 - 1 + 1 + 1 = 3, +1 + 1 + 1 - 1 + 1 = 3, +1 + 1 + 1 + 1 - 1 = 3.
**Example 2**

```
Input:  nums = [1], target = 1
Output: 1
```

Only the expression +1 evaluates to 1.
**Example 3**

```
Input:  nums = [0,0,1], target = 1
Output: 4
```

The 1 must get a '+'. Each 0 can independently get '+' or '-', giving 2 * 2 = 4 different expressions that all evaluate to 1.

## Constraints

- `1 <= nums.length <= 20`
- `0 <= nums[i] <= 1000`
- `0 <= sum(nums[i]) <= 1000`
- `-1000 <= target <= 1000`

## Hints

<details><summary>Hint 1</summary>

Try a DP over reachable sums with their counts.

</details>

<details><summary>Hint 2</summary>

Each number adds two transitions: +x and -x.

</details>

<details><summary>Hint 3</summary>

Or turn it into a subset-sum count: P - N = target and P + N = total.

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
5
1 1 1 1 1
3
```

Expected output:

```
5
```

