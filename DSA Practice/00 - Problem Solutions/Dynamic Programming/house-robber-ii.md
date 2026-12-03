# House Robber II

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: direct circular-state recursion versus two linear House Robber runs excluding one end each.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/house-robber-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/house-robber-ii

## 1. Problem Statement

**Problem Summary:** Houses are arranged in a CIRCLE (the first and last houses are also considered adjacent). Given the money in each house, return the maximum amount robbable without robbing two adjacent houses.

![](../images/house-robber-ii/1785433607689-271992636.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums array, arranged in a circle |
| Output | Maximum sum achievable with no two circularly-adjacent elements chosen |
| Key Insight | The first and last house cannot BOTH be robbed, so the answer is the better of two LINEAR House Robber runs, each excluding one of them |
| Constraints | Up to 100 houses |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Houses in a circle, first and last are also adjacent" | Split the circular constraint into two simpler LINEAR sub-problems: one excluding the first house, one excluding the last house, since at most one of them can ever be robbed |

---

## 3. Understand the Problem

The only real difference from the plain (linear) House Robber problem is that the first and last houses are now ALSO considered adjacent, meaning they cannot BOTH be robbed. This single additional constraint can be handled by running the ORIGINAL linear House Robber algorithm twice: once on the array EXCLUDING the last house, and once EXCLUDING the first house, then taking the better of the two results, since at least one of the two houses must be excluded from consideration in any valid answer.

> **Analogy: Robbing Houses Arranged Around a Circular Driveway**
> 
> Picture houses arranged around a circular driveway, where the very first and very last house are also next-door neighbors. Since these two special neighbors can never BOTH be robbed, considering two separate straight-line scenarios (excluding one house or the other) covers every valid possibility.

![](../images/house-robber-ii/1785433609730-915306239.png)

*Run the linear House Robber twice, excluding the first house in one run and the last house in the other*

---

## 4. Understand with Examples

### Example: nums = [2, 3, 2]

Maximum = 3 (rob only the middle house, since the first and last are circularly adjacent to each other and would conflict).

### Example: nums = [1, 2, 3, 1]

Maximum = 4 (rob houses at positions 0 and 2, values 1 and 3, excluding the last house from consideration).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: In any valid robbery plan, EITHER the first house is robbed, OR it is not; the same applies to the last house, and they cannot BOTH be robbed since they are circularly adjacent.  
>   
> Observation 2: If the last house is definitely NOT robbed, the problem reduces exactly to the plain linear House Robber problem on the array WITHOUT its last element.  
>   
> Observation 3: Symmetrically, if the first house is definitely NOT robbed, the problem reduces to the plain linear House Robber problem on the array WITHOUT its first element.  
>   
> Observation 4: Since every valid plan falls into at least one of these two cases (first not robbed, or last not robbed), the true answer is simply the BETTER of running the plain linear algorithm on these two overlapping slices.

This leads to reusing the plain linear House Robber algorithm twice, on two slightly different slices of the array, taking the better result.

---

## 6. Brute Force Solution

Recursively try robbing or skipping each house in the circular arrangement directly, tracking whether the FIRST house was robbed to correctly enforce the circular adjacency constraint at the end.

**python**

```python
def rob_circular_brute(nums, i, n, first_robbed, robbed_last_decision_pending):
    # Conceptually: recursively try rob/skip at every house, tracking
    # whether the FIRST house was robbed, so the constraint against
    # robbing the LAST house (if the first was robbed) can be enforced
    # correctly at the very end. This requires threading extra state
    # through the recursion beyond the plain linear version.
    pass
```

**java**

```java
// Conceptually: recursively try robbing or skipping each house in the
// circular arrangement, tracking whether the first house was robbed so
// the constraint against robbing the last house can be enforced
// correctly. This requires threading extra state through the recursion,
// more complex than the plain linear version, and still exponential
// without memoization.
```

### Why the code is written this way

- Directly tracking the circular constraint through recursion handles it correctly but requires extra state.
- This is both more complex to implement AND still exponential without memoization; splitting into two linear sub-problems is both simpler and directly efficient by reusing the already-known linear solution.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization.  
> **Space:** O(n) recursion depth, plus extra state tracking.

**Limitation:** splitting the circular problem into two independent LINEAR sub-problems avoids the need for extra state tracking entirely, directly reusing the efficient linear algorithm.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Handle the trivial case of exactly one house directly (rob it, since there is no circular conflict with itself). Otherwise, run the plain linear House Robber algorithm (two rolling variables) on the array EXCLUDING the last house, then again on the array EXCLUDING the first house, and return the LARGER of the two results.

Reuse the plain linear House Robber algorithm twice, on two overlapping slices excluding the first or last house respectively.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3, 1]

| Slice | Linear House Robber result |
|---|---|
| Excluding the last house: [1, 2, 3] | max(1+3, 2) = 4 |
| Excluding the first house: [2, 3, 1] | max(2+1, 3) = 3 |
| Final answer | max(4, 3) = 4 |

**python**

```python
def rob_linear(arr):
    prev, curr = 0, 0
    for n in arr:
        prev, curr = curr, max(curr, prev + n)
    return curr

def rob_circular(nums):
    if len(nums) == 1:
        return nums[0]
    return max(rob_linear(nums[1:]), rob_linear(nums[:-1]))    # exclude first, or exclude last
```

**java**

```java
public class Main {
    static int robLinear(int[] arr, int start, int end) {
        int prev = 0, curr = 0;
        for (int i = start; i < end; i++) {
            int next = Math.max(curr, prev + arr[i]);
            prev = curr;
            curr = next;
        }
        return curr;
    }

    static int rob(int[] nums) {
        int n = nums.length;
        if (n == 1) return nums[0];
        return Math.max(robLinear(nums, 1, n), robLinear(nums, 0, n - 1));   // exclude first, or exclude last
    }
}
```

**cpp**

```cpp
int robLinear(vector<int>& arr, int start, int end) {
    int prev = 0, curr = 0;
    for (int i = start; i < end; i++) {
        int next = max(curr, prev + arr[i]);
        prev = curr;
        curr = next;
    }
    return curr;
}

int rob(vector<int>& nums) {
    int n = nums.size();
    if (n == 1) return nums[0];
    return max(robLinear(nums, 1, n), robLinear(nums, 0, n - 1));            // exclude first, or exclude last
}
```

### Why This Works

Since the first and last houses can never BOTH be robbed (due to circular adjacency), any valid optimal plan must exclude at least one of them entirely from consideration; running the well-understood LINEAR House Robber algorithm on the slice excluding the last house covers every plan where the last house is never robbed, and running it on the slice excluding the first house covers every plan where the first house is never robbed, together covering every possible valid plan, so taking the better of the two results is guaranteed correct.

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear passes.  
> **Space:** O(1) extra (or O(n) if slices are physically copied).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive with extra circular-state tracking | Exponential | O(n) recursion depth plus extra state | Correct, but complex and slow. |
| Two linear House Robber runs, take the better | O(n) | O(1) extra | The expected, elegant solution. |

---

## 11. Key Takeaways

House Robber II is a clean example of reducing a more complex CIRCULAR constraint into two simpler, already-solved LINEAR sub-problems, rather than modifying the core algorithm directly.

### Common Mistakes

- Forgetting the special case of exactly one house (where there is no actual circular conflict, since a house cannot be adjacent to itself).
- Attempting to directly modify the linear algorithm to handle circularity instead of the simpler reduction to two linear sub-problems.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly one house | Rob it directly, no circular conflict exists. |
| Exactly two houses | They are circularly adjacent to EACH OTHER twice over, so rob only the larger one. |

### Interview Tips

Explicitly stating "reduce the circular problem to two linear sub-problems, since the first and last house can never both be robbed" demonstrates a valuable general problem-reduction skill.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the first and last elements are also considered adjacent (circular)"**, think: solve it as two overlapping linear sub-problems, excluding one end in each.

### Interview Follow-up Questions

- How would you solve House Robber III, where houses are arranged in a BINARY TREE instead of a line or circle?

### Pattern Connections

- House Robber and House Robber III, forming a family of problems sharing the core "skip versus take" DP idea across different arrangements.

> **Complexity Summary**
> 
> The direct circular-recursion approach is both complex and exponential without memoization; the two-linear-runs approach costs O(n), the standard efficient and elegant solution.

---

## 12. Final Summary

- **Pattern:** reducing a circular constraint into two overlapping linear sub-problems.
- **Core Idea:** the first and last houses can never both be robbed, so run linear House Robber twice, excluding one end each time.
- **Time:** exponential for the direct circular-recursion approach, O(n) for the two-linear-runs approach.
- **Space:** O(n) recursion depth plus extra state for the direct approach, O(1) extra for the two-linear-runs approach.
- **Most Important Observation:** a circular constraint often reduces cleanly to a small number of linear sub-problems.
- **Interview Difficulty:** a clean, moderately easy DP variant once the reduction is spotted.
- **One line memory trick:** exclude the first, or exclude the last, take the better.

---

# Practice in the code editor

## Problem

You are a professional robber planning to rob houses along a street. Each house has a certain amount of money stashed. All houses at this place are arranged in a circle. That means the first house is the neighbor of the last one. Meanwhile, adjacent houses have a security system connected, and it will automatically contact the police if two adjacent houses were broken into on the same night.

Given an integer array nums representing the amount of money of each house, return the maximum amount of money you can rob tonight without alerting the police.

Notes:
- Houses i and i + 1 are adjacent, and house n - 1 is also adjacent to house 0, so the first and the last house can never both be robbed.
- When there is only one house it has no neighbor, so you can simply rob it.
- You may skip any number of houses, and a house may hold 0 money.

Input format: the first line contains an integer n, the number of houses. The second line contains n space separated integers nums[0], nums[1], ..., nums[n - 1], in order around the circle.

Output format: print a single integer, the maximum amount of money that can be robbed.

## Examples

**Example 1**

```
Input:  nums = [2,3,2]
Output: 3
```

You cannot rob house 1 (money = 2) and then rob house 3 (money = 2), because they are adjacent houses in the circle. Robbing house 2 alone gives 3, which is the best.
**Example 2**

```
Input:  nums = [1,2,3,1]
Output: 4
```

Rob house 1 (money = 1) and then rob house 3 (money = 3).
Total amount you can rob = 1 + 3 = 4.

## Constraints

- `1 <= nums.length <= 100`
- `0 <= nums[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

The first and last houses can never both be robbed.

</details>

<details><summary>Hint 2</summary>

Run the plain linear House Robber on the array excluding the last house.

</details>

<details><summary>Hint 3</summary>

Run it again excluding the first house; take the better result.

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
3
2 3 2
```

Expected output:

```
3
```

