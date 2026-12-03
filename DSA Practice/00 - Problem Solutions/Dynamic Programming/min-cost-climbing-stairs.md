# Min Cost Climbing Stairs

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: recursive exploration of both step choices versus a bottom-up 1D DP array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/min-cost-climbing-stairs  
Code editor: https://algorithmxlr8.io/solve-dsa/min-cost-climbing-stairs

## 1. Problem Statement

**Problem Summary:** Given an array cost where cost[i] is the cost of stepping on stair i, and you may start from step 0 or step 1, and from any step can climb 1 or 2 steps, find the minimum cost to reach the top (just past the last stair).

![](../images/min-cost-climbing-stairs/1785432825372-378443418.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | cost array |
| Output | Minimum total cost to reach past the final step |
| Goal | dp[i] = minimum cost to REACH step i, built from dp[i-1] and dp[i-2] |
| Constraints | Up to 1000 steps |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Reach a position by taking 1 or 2 steps at a time, minimizing cost" | A classic 1D DP: the cost to reach step i depends only on the cost to reach the two immediately preceding steps |

---

## 3. Understand the Problem

Let dp[i] be the minimum cost to REACH step i (before paying to step further). Since a step can only be entered from one step back or two steps back, dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2]); the answer is dp[n] (reaching past the last stair, index n, where n is the array length).

> **Analogy: Cheapest Way to Reach the Top of a Toll Staircase**
> 
> Picture a staircase where every step charges a toll to step ON it, and you can hop up either 1 or 2 steps at a time. The cheapest way to reach any given step is whichever of the two immediately preceding steps, plus its toll, is cheaper.

![](../images/min-cost-climbing-stairs/1785432827246-700348006.png)

*dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2])*

---

## 4. Understand with Examples

### Example: cost = [10, 15, 20]

Minimum cost = 15 (start at step 1, paying 15, then step directly to the top).

### Example: cost = [1, 100, 1, 1, 1, 100, 1, 1, 100, 1]

Minimum cost = 6.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: dp[0] and dp[1] are both 0, since starting at either step 0 or step 1 costs nothing to REACH (the cost is paid only when leaving that step).  
>   
> Observation 2: For i from 2 to n, dp[i] can only be reached from i-1 or i-2, paying that step's cost to leave it, so dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2]).  
>   
> Observation 3: The final answer is dp[n] (n being the array length), representing reaching just past the last stair.

This leads to a simple 1D bottom-up DP array, filled left to right using only the two previous values.

---

## 6. Brute Force Solution

Recursively try both choices (stepping 1 or 2) from every position, without memoization, exploring every possible path to the top.

**python**

```python
def min_cost_brute(cost, i):
    if i >= len(cost):
        return 0
    return cost[i] + min(min_cost_brute(cost, i + 1), min_cost_brute(cost, i + 2))    # try BOTH choices

def min_cost_climbing_stairs_brute(cost):
    return min(min_cost_brute(cost, 0), min_cost_brute(cost, 1))
```

**java**

```java
// Conceptually: recursively try stepping 1 or 2 from every position,
// without memoization, exploring every possible path. Correct, but
// recomputes the same sub-positions repeatedly, costing exponential time.
```

### Why the code is written this way

- Trying both choices recursively directly implements the definition.
- This recomputes the same positions repeatedly across different paths, costing exponential time; a bottom-up DP array reuses previously computed results directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to n) without memoization.  
> **Space:** O(n) recursion depth.

**Limitation:** a bottom-up DP array computes each position's cost exactly once, reusing the two previous values directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a dp array of size n+1, with dp[0] = dp[1] = 0. For i from 2 to n, set dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2]). Return dp[n].

Use a bottom-up 1D DP array, each entry computed once from the two previous entries.

---

## 9. Optimized Solution

### Dry run for cost = [10, 15, 20]

| i | dp[i] |
|---|---|
| 0 | 0 |
| 1 | 0 |
| 2 | min(0+15, 0+10) = 10 |
| 3 (answer) | min(10+20, 0+15) = 15 |

**python**

```python
def min_cost_climbing_stairs(cost):
    n = len(cost)
    dp = [0] * (n + 1)
    for i in range(2, n + 1):
        dp[i] = min(dp[i - 1] + cost[i - 1], dp[i - 2] + cost[i - 2])   # cheapest way to REACH step i
    return dp[n]
```

**java**

```java
public class Main {
    static int minCostClimbingStairs(int[] cost) {
        int n = cost.length;
        int[] dp = new int[n + 1];
        for (int i = 2; i <= n; i++) {
            dp[i] = Math.min(dp[i - 1] + cost[i - 1], dp[i - 2] + cost[i - 2]);   // cheapest way to REACH step i
        }
        return dp[n];
    }
}
```

**cpp**

```cpp
int minCostClimbingStairs(vector<int>& cost) {
    int n = cost.size();
    vector<int> dp(n + 1, 0);
    for (int i = 2; i <= n; i++) {
        dp[i] = min(dp[i - 1] + cost[i - 1], dp[i - 2] + cost[i - 2]);       // cheapest way to REACH step i
    }
    return dp[n];
}
```

### Why This Works

Since any step can only be reached from exactly one step back or two steps back, dp[i] correctly captures the minimum cost to reach step i by considering both possible predecessors and their costs to leave; building this bottom-up ensures dp[i-1] and dp[i-2] are already correctly computed by the time dp[i] needs them.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the dp array (reducible to O(1) using two rolling variables).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try both choices, no memoization | O(2^n) | O(n) recursion depth | Correct, but exponential. |
| Bottom-up 1D DP array | O(n) | O(n), reducible to O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Min Cost Climbing Stairs is a foundational 1D DP problem, directly analogous to the classic climbing stairs / Fibonacci-style recurrence.

### Common Mistakes

- Confusing "cost to reach step i" with "cost of step i itself", leading to an off-by-one error in the recurrence.
- Forgetting the answer is dp[n] (past the last stair), not dp[n-1].

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only 2 steps | The answer is simply the cheaper of the two starting steps. |
| All costs are 0 | The answer is 0. |

### Interview Tips

Explicitly stating "dp[i] is the cost to REACH step i, not step i's own cost" clarifies the recurrence precisely.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum cost to climb stairs, 1 or 2 at a time"**, think: a 1D DP array built from the two previous positions.

### Interview Follow-up Questions

- How would you reduce the space to O(1) using just two rolling variables instead of a full array?

### Pattern Connections

- Climbing Stairs and House Robber, both share this same "combine the two previous positions" 1D DP structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^n); the bottom-up DP array costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 1D bottom-up dynamic programming, combining the two previous positions.
- **Core Idea:** dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2]), the cheapest way to REACH step i.
- **Time:** O(2^n) for the brute force, O(n) for the DP approach.
- **Space:** O(n) recursion depth for the brute force, O(n) (reducible to O(1)) for the DP approach.
- **Most Important Observation:** dp[i] tracks the cost to REACH a step, not the step's own cost.
- **Interview Difficulty:** a foundational, easy 1D DP problem.
- **One line memory trick:** cheapest of the two steps behind, plus their cost.

---

# Practice in the code editor

## Problem

You are given an integer array cost where cost[i] is the cost of ith step on a staircase. Once you pay the cost, you can either climb one or two steps.

You can either start from the step with index 0, or the step with index 1.

Return the minimum cost to reach the top of the floor.

The top of the floor is the position just past the last step (index n). You only pay for the steps you stand on, and reaching the top itself costs nothing.

Input format: the first line contains an integer n, the number of steps. The second line contains the n integers of cost separated by spaces.

Output format: print a single integer, the minimum total cost to reach the top.

## Examples

**Example 1**

```
Input:  cost = [10,15,20]
Output: 15
```

You will start at index 1.
- Pay 15 and climb two steps to reach the top.
The total cost is 15.
**Example 2**

```
Input:  cost = [1,100,1,1,1,100,1,1,100,1]
Output: 6
```

You will start at index 0.
- Pay 1 and climb two steps to reach index 2.
- Pay 1 and climb two steps to reach index 4.
- Pay 1 and climb two steps to reach index 6.
- Pay 1 and climb one step to reach index 7.
- Pay 1 and climb two steps to reach index 9.
- Pay 1 and climb one step to reach the top.
The total cost is 6.

## Constraints

- `2 <= cost.length <= 1000`
- `0 <= cost[i] <= 999`

## Hints

<details><summary>Hint 1</summary>

dp[i] is the minimum cost to REACH step i, not step i's own cost.

</details>

<details><summary>Hint 2</summary>

dp[i] = min(dp[i-1] + cost[i-1], dp[i-2] + cost[i-2]).

</details>

<details><summary>Hint 3</summary>

The answer is dp[n], one past the last stair.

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
10 15 20
```

Expected output:

```
15
```

