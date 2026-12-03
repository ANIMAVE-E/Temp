# Partition Equal Subset Sum

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, dynamic-programming · Category: Dynamic Programming

> Trying every subset directly versus dynamic programming that tracks every reachable sum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/partition-equal-subset-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/partition-equal-subset-sum

## 1. Problem Statement

**Problem Summary:** Given an array of positive integers nums, return true if the array can be split into two subsets such that the sum of the values in both subsets is equal.

![](../images/partition-equal-subset-sum/1786177017212-48356560.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of positive integers. |
| Output | A boolean, true if the array can be partitioned into two equal sum subsets, false otherwise. |
| Constraint | Every element must belong to exactly one of the two subsets, none left out. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Subset sum dynamic programming, reducing the problem to checking whether some subset sums to exactly half the total. |
| Difficulty | Intermediate |
| Tags | Arrays, Dynamic Programming |
| Interview Focus | Recognising that an equal split is only possible if the total sum is even, and that finding one subset summing to half the total automatically determines the other. |

---

## 3. Understand the Problem

If the array can be split into two subsets with equal sums, each subset must sum to exactly half the total sum of the array. This turns the partition question into a search for a single subset with a specific target sum.

> **Imagine a pile of coins with different values, and the goal of splitting them into two stacks worth exactly the same amount. Since both stacks together must equal the total value of all the coins, each stack individually must be worth exactly half that total, so the real question becomes whether any selection of coins can add up to precisely that half.**
> 
> Analogy: Splitting A Pile Of Coins Into Two Equal Value Stacks

![](../images/partition-equal-subset-sum/1786177018139-398753345.png)

*Splitting into 1, 5, 5 and 11 gives two subsets that both sum to 11*

---

## 4. Understand with Examples

### Example: nums equal to 1, 5, 11, 5

| Step | Result |
|---|---|
| Total sum is 22, half is 11 | target to reach is 11 |
| Subset 1, 5, 5 sums to 11, remaining subset is just 11 | both equal 11 |
| Answer | true |

### Example: nums equal to 1, 2, 3, 5

| Step | Result |
|---|---|
| Total sum is 11, which is odd | cannot be split evenly at all |
| Answer | false |

### Edge case: a single element array

A single element cannot be split into two non empty groups with equal sum unless that element is 0, which is not possible here since all elements are positive, so the answer is always false.

---

## 5. How Should We Think?

The first and cheapest check is whether the total sum is even at all, since an odd total can never be split into two equal integer halves.

> 💡 **How Should We Think?**
> 
> Observation 1: If the total sum is odd, no equal split is possible at all, since two equal integers can never add up to an odd number.  
>   
> Observation 2: If the total sum is even, the problem becomes exactly the classic subset sum question, does some subset of the array sum to precisely half the total.  
>   
> Observation 3: This can be tracked with dynamic programming, maintaining the full set of sums reachable using some subset of the numbers considered so far.  
>   
> Observation 4: For each number, every previously reachable sum can either stay the same, by leaving this number out, or increase by this number's value, by including it, growing the set of reachable sums step by step.

![](../images/partition-equal-subset-sum/1786177018906-621265168.png)

*The problem reduces exactly to checking if a subset sums to half the total*

Reducing the problem to a subset sum target of exactly half the total turns it into a well known dynamic programming pattern.

---

## 6. Brute Force Solution

Try every possible subset of the array directly, and check whether its sum equals exactly half the total sum.

### Step by step algorithm

- Compute the total sum of the array, and reject immediately if it is odd.
- Try every possible subset of the array.
- Check if any subset sums to exactly half the total.

![](../images/partition-equal-subset-sum/1786177019590-675426166.png)

*Brute force, try every possible subset and check its sum directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool tryCombinations(vector<int>& nums, int index, int remaining) {
    if (remaining == 0) return true;
    if (index == (int)nums.size() || remaining < 0) return false;
    return tryCombinations(nums, index + 1, remaining - nums[index])   // include this number
        || tryCombinations(nums, index + 1, remaining);                 // exclude this number
}

bool canPartition(vector<int>& nums) {
    int total = accumulate(nums.begin(), nums.end(), 0);
    if (total % 2 != 0) return false;
    return tryCombinations(nums, 0, total / 2);       // tries every subset directly
}

int main() {
    vector<int> nums = {1, 5, 11, 5};
    cout << boolalpha << canPartition(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    boolean tryCombinations(int[] nums, int index, int remaining) {
        if (remaining == 0) return true;
        if (index == nums.length || remaining < 0) return false;
        return tryCombinations(nums, index + 1, remaining - nums[index])    // include this number
            || tryCombinations(nums, index + 1, remaining);                   // exclude this number
    }

    boolean canPartition(int[] nums) {
        int total = 0;
        for (int v : nums) total += v;
        if (total % 2 != 0) return false;
        return tryCombinations(nums, 0, total / 2);        // tries every subset directly
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.canPartition(new int[]{1, 5, 11, 5}));
    }
}
```

**python**

```python
def try_combinations(nums, index, remaining):
    if remaining == 0:
        return True
    if index == len(nums) or remaining < 0:
        return False
    return (try_combinations(nums, index + 1, remaining - nums[index]) or   # include this number
            try_combinations(nums, index + 1, remaining))                    # exclude this number


def can_partition(nums):
    total = sum(nums)
    if total % 2 != 0:
        return False
    return try_combinations(nums, 0, total // 2)         # tries every subset directly


if __name__ == "__main__":
    print(can_partition([1, 5, 11, 5]))
```

### Why the code is written this way

- Every number is either included or excluded at each step, guaranteeing every possible subset is eventually tried.
- Stopping early once remaining reaches exactly 0 avoids unnecessary further exploration down that specific branch.

---

## 7. Analyze the Brute Force

This correctly finds whether a subset summing to half the total exists, since every possible subset is considered.

> **Note**
> 
> **Time:** O of 2 to the power n, trying every possible inclusion or exclusion choice for each number.  
> **Space:** O(n), for the recursion depth.

**Limitation:** many different subsets end up producing the exact same running sum along the way, and this repeated work is never reused.

---

## 8. Optimize the Solution

> 💡 **Why Tracking Reachable Sums Directly Is Faster**
> 
> Why trying every subset directly is wasteful: many different combinations of earlier numbers can reach the exact same running sum, and once a sum is known to be reachable, it does not matter which specific numbers were used to reach it.  
>   
> What changes: track the full set of sums reachable using the numbers considered so far, using a boolean array indexed by sum value, updating it as each number is processed, instead of exploring every individual combination.

Create a boolean array of size half the total sum, plus one, marking sum 0 as reachable to start. For each number in the array, update the reachable sums from the highest possible sum down to the number's value, marking a new sum as reachable if the sum minus this number was already reachable before this number was considered.

---

## 9. Optimized Solution

Each number is processed once, updating which sums are reachable, without ever exploring individual subsets directly.

### Dry run for nums equal to 1, 5, 11, 5, target half equal to 11

| Number Processed | New Reachable Sums Added |
|---|---|
| 1 | 1 |
| 5 | 5, 6 |
| 11 | 11, 12, 16, 17 |
| 5 | already includes 11, target reached |

![](../images/partition-equal-subset-sum/1786177020556-10761403.png)

*Each number either stays out of a subset or joins it, growing the set of reachable sums*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canPartition(vector<int>& nums) {
    int total = accumulate(nums.begin(), nums.end(), 0);
    if (total % 2 != 0) return false;
    int target = total / 2;
    vector<bool> reachable(target + 1, false);
    reachable[0] = true;
    for (int num : nums) {
        for (int s = target; s >= num; s--) {
            if (reachable[s - num]) reachable[s] = true;   // this sum becomes reachable by including num
        }
    }
    return reachable[target];
}

int main() {
    vector<int> nums = {1, 5, 11, 5};
    cout << boolalpha << canPartition(nums) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    boolean canPartition(int[] nums) {
        int total = 0;
        for (int v : nums) total += v;
        if (total % 2 != 0) return false;
        int target = total / 2;
        boolean[] reachable = new boolean[target + 1];
        reachable[0] = true;
        for (int num : nums) {
            for (int s = target; s >= num; s--) {
                if (reachable[s - num]) reachable[s] = true;   // this sum becomes reachable by including num
            }
        }
        return reachable[target];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.canPartition(new int[]{1, 5, 11, 5}));
    }
}
```

**python**

```python
def can_partition(nums):
    total = sum(nums)
    if total % 2 != 0:
        return False
    target = total // 2
    reachable = [False] * (target + 1)
    reachable[0] = True
    for num in nums:
        for s in range(target, num - 1, -1):
            if reachable[s - num]:
                reachable[s] = True         # this sum becomes reachable by including num
    return reachable[target]


if __name__ == "__main__":
    print(can_partition([1, 5, 11, 5]))
```

### Why This Works

The reachable array always accurately reflects every sum achievable using some subset of the numbers processed so far. Updating it from the highest sum down to the current number's value ensures each number is only used once per subset being built, since a lower, already updated value from earlier in the same pass is never reused within the same number's update step. By the time every number has been processed, reachable at the target index correctly reflects whether some subset sums to exactly half the total.

> **Note**
> 
> **Time:** O of n times target, where target is half the total sum.  
> **Space:** O of target, for the reachable array.

---

## 10. Complexity Comparison

![](../images/partition-equal-subset-sum/1786177021223-841757116.png)

*Tracking reachable sums with dynamic programming avoids ever building an actual subset*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subset directly | O of 2 to the power n | O(n) | Correct but exponential, too slow for larger arrays. |
| Dynamic programming over reachable sums | O of n times target | O of target | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is the standard introduction to the subset sum dynamic programming pattern, reused across many variations asking whether some selection can reach a specific target.

### Common Mistakes

- Forgetting the early odd total check, which is a cheap and immediate rejection.
- Updating the reachable array from low to high instead of high to low, which would incorrectly allow the same number to be used more than once within a single subset.
- Confusing this with the coin change style problem where numbers can be reused freely, when here each number is used at most once.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Odd total sum | Immediately false, no equal split is possible. |
| Array with a single very large value larger than half the total on its own | Correctly still checked through the same dynamic programming, and would be excluded if it alone exceeds the target. |
| All elements equal | Often splits evenly if there is an even count of them summing appropriately. |

### Interview Tips

Mention the odd sum shortcut immediately, since it is a simple, fast rejection that interviewers appreciate seeing stated before diving into the full dynamic programming solution.

> **Note**
> 
> If the interviewer asks **"how would you also return one such valid subset, not just true or false"**, think: track, alongside reachability, which number was used to first make each sum reachable, then walk that chain backward from the target once found.

### Interview Follow-up Questions

- How would you extend this to split the array into three equal sum subsets instead of two?
- How would you count the total number of ways to reach the target sum, not just whether it is possible?
- What changes if negative numbers were also allowed in the array?

### Pattern Connections

- Target Sum, which uses this exact same subset sum reachability idea, reframed as assigning plus or minus signs to numbers.
- Coin Change and Coin Change II, related but distinct dynamic programming problems where numbers can be reused multiple times.

> **Note**
> 
> Brute force: O of 2 to the power n time, O(n) space. Optimized: O of n times target time, O of target space.

---

## 12. Final Summary

- **Pattern:** subset sum dynamic programming, tracking every sum reachable using the numbers processed so far.
- **Core Idea:** an equal split exists exactly when some subset of the array sums to precisely half the total.
- **Time:** O of 2 to the power n for the brute force, O of n times target for the optimized version.
- **Space:** O(n) for the brute force, O of target for the optimized version.
- **Most Important Observation:** an odd total sum immediately rules out any equal split, a cheap upfront check.
- **Interview Difficulty:** medium, a classic first exposure to the subset sum dynamic programming pattern.
- **One line memory trick:** reject odd totals immediately, otherwise check if half the total is a reachable subset sum.

---

# Practice in the code editor

## Problem

Given an integer array nums, return true if you can partition the array into two subsets such that the sum of the elements in both subsets is equal or false otherwise.

Every element must go into exactly one of the two subsets. The two subsets together contain all the elements, so a valid partition exists exactly when some subset of nums sums to half of the total sum. If the total sum is odd, the answer is always false. Since every element is positive, an array with a single element can never be balanced.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print true if such a partition exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [1,5,11,5]
Output: true
```

The array can be partitioned as [1, 5, 5] and [11]. Both subsets sum to 11.
**Example 2**

```
Input:  nums = [1,2,3,5]
Output: false
```

The array cannot be partitioned into equal sum subsets: the total 11 is odd.
**Example 3**

```
Input:  nums = [2,2]
Output: true
```

Put one 2 in each subset; both sums are 2.

## Constraints

- `1 <= nums.length <= 200`
- `1 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

An odd total can never be split equally.

</details>

<details><summary>Hint 2</summary>

Otherwise ask: can some subset reach total / 2?

</details>

<details><summary>Hint 3</summary>

Use a 0/1 knapsack boolean DP (or a bitset).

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
4
1 5 11 5
```

Expected output:

```
true
```

