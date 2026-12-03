# House Robber

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: recursive exploration of rob/skip choices versus two rolling variables.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/house-robber  
Code editor: https://algorithmxlr8.io/solve-dsa/house-robber

## 1. Problem Statement

**Problem Summary:** Given an array nums representing money stashed in houses along a street, where robbing two ADJACENT houses triggers an alarm, return the maximum amount of money that can be robbed without ever robbing two adjacent houses.

![](../images/house-robber/1785433111938-938331992.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums array |
| Output | Maximum sum achievable with no two chosen elements adjacent |
| Goal | At each house, choose the better of skipping it or robbing it (its value plus the best from two houses back) |
| Constraints | Up to 100 houses |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "No two adjacent elements can both be chosen, maximize the sum" | A classic 1D DP: the best answer up to house i is the better of skipping house i (keep the previous best) or robbing it (its value plus the best up to house i-2) |

---

## 3. Understand the Problem

At every house, there are exactly two choices: skip it (carrying forward the best total achievable using houses before it) or rob it (adding its value to the best total achievable using houses BEFORE its immediate neighbor, since that neighbor cannot also be robbed). The better of these two choices at each house builds up the final answer.

> **Analogy: Picking Non-Adjacent Seats at a Theater to Maximize Total Ticket Value**
> 
> Picture choosing seats along a single row to maximize total value, but no two chosen seats can be next to each other. At each seat, the best total achievable is either skipping it (keeping the best total from seats before it) or taking it (its value plus the best total from seats two positions back, since the immediate neighbor is now off limits).

![](../images/house-robber/1785433113859-801680732.png)

*At each house: best of skipping it, or robbing it plus the best from two houses back*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 1]

Maximum = 4 (rob houses with values 1 and 3, at positions 0 and 2).

### Example: nums = [2, 7, 9, 3, 1]

Maximum = 12 (rob houses with values 2, 9, and 1, at positions 0, 2, and 4).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Define best(i) as the maximum achievable using only the first i houses.  
>   
> Observation 2: At house i, either it is SKIPPED (best(i) = best(i-1)), or it is ROBBED (best(i) = nums[i] + best(i-2), since house i-1 must then be skipped).  
>   
> Observation 3: best(i) is simply the LARGER of these two choices.  
>   
> Observation 4: Since only the two immediately preceding best values are ever needed, two rolling variables suffice instead of a full array.

This leads to two rolling variables tracking the best totals up to the two previous houses, updated as the array is scanned left to right.

---

## 6. Brute Force Solution

Recursively try both choices (rob or skip) at every house, without memoization, exploring every valid combination.

**python**

```python
def rob_brute(nums, i):
    if i >= len(nums):
        return 0
    skip = rob_brute(nums, i + 1)                         # skip this house
    take = nums[i] + rob_brute(nums, i + 2)                 # rob this house, skip the next
    return max(skip, take)
```

**java**

```java
// Conceptually: recursively try both robbing and skipping at every
// house, without memoization, exploring every valid non-adjacent
// combination. Correct, but recomputes the same sub-positions
// repeatedly, costing exponential time.
```

### Why the code is written this way

- Trying both choices recursively directly implements the definition.
- This recomputes the same positions repeatedly across different branches, costing exponential time; two rolling variables reuse previously computed results directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to n) without memoization.  
> **Space:** O(n) recursion depth.

**Limitation:** two rolling variables, updated left to right, compute the same answer using only O(1) extra space and O(n) time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain two rolling variables, prev (the best total up to two houses back) and curr (the best total up to one house back), both starting at 0. For each house value n in nums, compute the new best as max(curr, prev + n) (skip versus rob), then shift: prev becomes the old curr, curr becomes the new best. After processing all houses, curr holds the final answer.

Use two rolling variables, updating them left to right as the array is scanned.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3, 1]

| House value | prev, curr before | New curr = max(curr, prev+value) |
|---|---|---|
| 1 | 0, 0 | max(0, 0+1)=1 |
| 2 | 0, 1 | max(1, 0+2)=2 |
| 3 | 1, 2 | max(2, 1+3)=4 |
| 1 (final) | 2, 4 | max(4, 2+1)=4 |

**python**

```python
def rob(nums):
    prev, curr = 0, 0
    for n in nums:
        prev, curr = curr, max(curr, prev + n)              # skip vs rob, then slide the window
    return curr
```

**java**

```java
public class Main {
    static int rob(int[] nums) {
        int prev = 0, curr = 0;
        for (int n : nums) {
            int next = Math.max(curr, prev + n);                  // skip vs rob
            prev = curr;
            curr = next;                                             // slide the window
        }
        return curr;
    }
}
```

**cpp**

```cpp
int rob(vector<int>& nums) {
    int prev = 0, curr = 0;
    for (int n : nums) {
        int next = max(curr, prev + n);                             // skip vs rob
        prev = curr;
        curr = next;                                                  // slide the window
    }
    return curr;
}
```

### Why This Works

Since the best total up to house i depends only on the best totals up to houses i-1 and i-2, maintaining exactly those two rolling values and updating them left to right correctly reconstructs the answer at every position, with the final curr value after processing all houses holding the maximum achievable total.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try both choices, no memoization | O(2^n) | O(n) recursion depth | Correct, but exponential. |
| Two rolling variables | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

House Robber is the foundational "no two adjacent elements" 1D DP problem, directly analogous in structure to the Fibonacci rolling-variable technique.

### Common Mistakes

- Forgetting that robbing house i requires skipping house i-1 (using best up to i-2, not i-1) in the "take" branch.
- Using an unnecessary full DP array when two rolling variables suffice.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single house | Rob it directly, the answer is its value. |
| All houses have value 0 | The answer is 0. |

### Interview Tips

Explicitly stating "at each house, compare skipping it against robbing it plus the best from two houses back" clarifies the recurrence directly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"maximize a sum with no two adjacent elements chosen"**, think: 1D DP comparing skip versus take at each position, using rolling variables.

### Interview Follow-up Questions

- How would this change if the houses were arranged in a CIRCLE (the first and last house are also considered adjacent)?

### Pattern Connections

- House Robber II (circular version) and Min Cost Climbing Stairs, both closely related 1D DP problems.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^n); the rolling-variable approach costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 1D dynamic programming with rolling variables, comparing "skip" versus "take" at each position.
- **Core Idea:** best(i) = max(best(i-1), nums[i] + best(i-2)).
- **Time:** O(2^n) for the brute force, O(n) for the DP approach.
- **Space:** O(n) recursion depth for the brute force, O(1) extra for the DP approach.
- **Most Important Observation:** robbing a house forces skipping its immediate neighbor, using the best total from two positions back.
- **Interview Difficulty:** a foundational, easy to medium 1D DP problem.
- **One line memory trick:** skip or take plus two-back, keep the larger.

---

# Practice in the code editor

## Problem

You are a professional robber planning to rob houses along a street. Each house has a certain amount of money stashed. The only constraint stopping you from robbing each of them is that adjacent houses have security systems connected, and it will automatically contact the police if two adjacent houses were broken into on the same night.

Given an integer array nums representing the amount of money of each house, return the maximum amount of money you can rob tonight without alerting the police.

Notes:
- Houses i and i + 1 are adjacent, so you can never rob two houses that stand next to each other.
- You may skip any number of houses, including two or more in a row.
- A house may hold 0 money, and robbing no house at all gives 0.

Input format: the first line contains an integer n, the number of houses. The second line contains n space separated integers nums[0], nums[1], ..., nums[n - 1].

Output format: print a single integer, the maximum amount of money that can be robbed.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1]
Output: 4
```

Rob house 1 (money = 1) and then rob house 3 (money = 3).
Total amount you can rob = 1 + 3 = 4.
**Example 2**

```
Input:  nums = [2,7,9,3,1]
Output: 12
```

Rob house 1 (money = 2), rob house 3 (money = 9) and rob house 5 (money = 1).
Total amount you can rob = 2 + 9 + 1 = 12.

## Constraints

- `1 <= nums.length <= 100`
- `0 <= nums[i] <= 400`

## Hints

<details><summary>Hint 1</summary>

At each house, compare skipping it versus robbing it.

</details>

<details><summary>Hint 2</summary>

Robbing a house uses the best total from two houses back.

</details>

<details><summary>Hint 3</summary>

Two rolling variables suffice; no full array needed.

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
1 2 3 1
```

Expected output:

```
4
```

