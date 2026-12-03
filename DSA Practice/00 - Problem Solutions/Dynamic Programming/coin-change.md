# Coin Change

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: unmemoized recursive coin exploration versus a bottom-up 1D DP array over amounts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/coin-change  
Code editor: https://algorithmxlr8.io/solve-dsa/coin-change

## 1. Problem Statement

**Problem Summary:** Given an array of coin denominations and a target amount, return the fewest number of coins needed to make up exactly that amount (using any denomination any number of times), or -1 if it cannot be made up at all.

![](../images/coin-change/1785433187810-27321454.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | coins array, amount |
| Output | Minimum number of coins summing to exactly amount, or -1 |
| Goal | dp[a] = fewest coins for amount a, built from dp[a-coin] for every usable coin denomination |
| Constraints | Up to 12 denominations, amount up to 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Fewest coins (unlimited supply) to reach an exact target amount" | The classic unbounded knapsack / coin change 1D DP: dp[a] built from dp[a - coin] for every coin denomination usable at amount a |

---

## 3. Understand the Problem

Let dp[a] be the fewest coins needed to make up amount a exactly. For each coin denomination that is not larger than a, using that coin means the remaining amount (a minus that coin) needs its own fewest-coins solution, plus this one coin. Taking the minimum over all usable coin denominations gives dp[a]. dp[0] is 0 (no coins needed for amount 0), and any amount that cannot be formed by any combination remains at infinity (later reported as -1).

> **Analogy: Making Exact Change With the Fewest Bills From an Unlimited Supply**
> 
> Picture making exact change for a target amount using an unlimited supply of a few bill denominations, wanting to use as FEW bills as possible. The fewest bills for a target amount is 1 (for whichever bill is used) plus the fewest bills for whatever amount remains after using that bill, minimized over every denomination choice.

![](../images/coin-change/1785433190187-922033785.png)

*dp[a] = 1 + min over every usable coin of dp[a - coin]*

---

## 4. Understand with Examples

### Example: coins = [1, 2, 5], amount = 11

Result: 3 (5 + 5 + 1 = 11, using three coins).

### Example: coins = [2], amount = 3

Result: -1 (amount 3 cannot be formed using only coins of denomination 2).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: dp[0] = 0, since no coins are needed to make amount 0.  
>   
> Observation 2: For any amount a greater than 0, using SOME coin c (where c <= a) means the remaining a-c needs its own fewest-coins solution, so this choice costs 1 + dp[a-c].  
>   
> Observation 3: dp[a] is the MINIMUM of this quantity over every usable coin denomination, since any one of them could be the "last coin used".  
>   
> Observation 4: If no coin denomination can ever bring an amount down to a validly reachable smaller amount, dp[a] remains at infinity, meaning that amount is unreachable, reported as -1 at the end.

This leads to a bottom-up 1D DP array over amounts from 0 to the target, each entry built from smaller, already-computed amounts.

---

## 6. Brute Force Solution

Recursively try every coin denomination at every remaining amount, without memoization, exploring every possible combination.

**python**

```python
def coin_change_brute(coins, amount):
    if amount == 0:
        return 0
    best = float('inf')
    for c in coins:
        if c <= amount:
            sub = coin_change_brute(coins, amount - c)          # try EVERY coin
            if sub != float('inf'):
                best = min(best, sub + 1)
    return best
```

**java**

```java
// Conceptually: recursively try every coin denomination at every
// remaining amount, without memoization, exploring every possible
// combination of coins. Correct, but recomputes the same remaining
// amounts repeatedly across different combinations, costing exponential
// time in the worst case.
```

### Why the code is written this way

- Trying every coin recursively at every amount directly implements the definition.
- This recomputes the same remaining amounts repeatedly across different coin combinations, costing exponential time; a bottom-up DP array computes each amount exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization, in the worst case.  
> **Space:** O(amount) recursion depth.

**Limitation:** a bottom-up DP array computes dp[a] for every amount from 0 to the target exactly once, reusing already-computed smaller amounts.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a dp array of size amount+1, initialized to infinity (representing "unreachable"), except dp[0] = 0. For each amount a from 1 to the target, for every coin denomination c not exceeding a, update dp[a] = min(dp[a], dp[a-c] + 1). After filling the entire array, if dp[amount] is still infinity, return -1; otherwise return dp[amount].

Use a bottom-up 1D DP array over amounts, each entry built from smaller amounts via every usable coin denomination.

---

## 9. Optimized Solution

### Dry run for coins = [1, 2, 5], small amounts

| Amount | dp value | Reasoning |
|---|---|---|
| 0 | 0 | base case |
| 1 | 1 | 1 coin of denomination 1 |
| 2 | 1 | 1 coin of denomination 2 |
| 5 | 1 | 1 coin of denomination 5 |
| 11 | 3 | 5 + 5 + 1, three coins |

**python**

```python
def coin_change(coins, amount):
    dp = [float('inf')] * (amount + 1)
    dp[0] = 0
    for a in range(1, amount + 1):
        for c in coins:
            if c <= a:
                dp[a] = min(dp[a], dp[a - c] + 1)              # best of using coin c here
    return -1 if dp[amount] == float('inf') else dp[amount]
```

**java**

```java
public class Main {
    static int coinChange(int[] coins, int amount) {
        int[] dp = new int[amount + 1];
        Arrays.fill(dp, Integer.MAX_VALUE / 2);
        dp[0] = 0;
        for (int a = 1; a <= amount; a++) {
            for (int c : coins) {
                if (c <= a) dp[a] = Math.min(dp[a], dp[a - c] + 1);       // best of using coin c here
            }
        }
        return dp[amount] >= Integer.MAX_VALUE / 2 ? -1 : dp[amount];
    }
}
```

**cpp**

```cpp
int coinChange(vector<int>& coins, int amount) {
    vector<int> dp(amount + 1, INT_MAX / 2);
    dp[0] = 0;
    for (int a = 1; a <= amount; a++) {
        for (int c : coins) {
            if (c <= a) dp[a] = min(dp[a], dp[a - c] + 1);                // best of using coin c here
        }
    }
    return dp[amount] >= INT_MAX / 2 ? -1 : dp[amount];
}
```

### Why This Works

Building dp bottom-up from amount 0 upward guarantees that whenever dp[a] is being computed, every dp[a-c] it depends on (for smaller amounts a-c) is already correctly finalized; taking the minimum over every usable coin denomination correctly considers every possible "last coin used", and unreachable amounts naturally stay at infinity, correctly signaling -1 at the end.

> **Time and Space Complexity**
> 
> **Time:** O(amount times number of coin denominations).  
> **Space:** O(amount) for the dp array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try every coin, no memoization | Exponential worst case | O(amount) recursion depth | Correct, but far too slow for large amounts. |
| Bottom-up 1D DP array | O(amount times coins) | O(amount) | The expected, efficient solution. |

---

## 11. Key Takeaways

Coin Change is the foundational unbounded knapsack-style 1D DP problem: each amount's answer is built from smaller amounts via every usable coin denomination.

### Common Mistakes

- Forgetting to initialize dp[0] = 0 correctly, throwing off every later computation.
- Using a value like 0 instead of infinity (or a suitably large sentinel) to represent "unreachable", causing incorrect minimum comparisons.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| amount = 0 | Returns 0 directly, no coins needed. |
| No combination of coins can reach the target amount | Returns -1. |

### Interview Tips

Explicitly stating "dp[a] considers every coin as a possible LAST coin used, taking the minimum" clarifies the recurrence and generalizes cleanly to unbounded-supply coin problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"fewest coins (unlimited supply) to reach an exact amount"**, think: a 1D DP array where each amount is built from smaller amounts via every coin denomination.

### Interview Follow-up Questions

- How would you also return ONE actual combination of coins achieving the minimum, not just the count?

### Pattern Connections

- Coin Change II (counting combinations rather than minimizing count) and Perfect Squares, both closely related unbounded knapsack DP problems.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs exponential time in the worst case; the bottom-up DP array costs O(amount times coins), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** unbounded knapsack-style 1D dynamic programming.
- **Core Idea:** dp[a] = 1 + min over every usable coin c of dp[a-c].
- **Time:** exponential worst case for the brute force, O(amount times coins) for the DP approach.
- **Space:** O(amount) recursion depth for the brute force, O(amount) for the DP approach.
- **Most Important Observation:** every coin denomination is considered as a possible "last coin used" at each amount.
- **Interview Difficulty:** a very frequently asked, foundational medium-level DP problem.
- **One line memory trick:** one plus the best remaining amount, over every coin.

---

# Practice in the code editor

## Problem

You are given an integer array coins representing coins of different denominations and an integer amount representing a total amount of money.

Return the fewest number of coins that you need to make up that amount. If that amount of money cannot be made up by any combination of the coins, return -1.

You may assume that you have an infinite number of each kind of coin.

Notes:
- The coins used must add up to exactly amount.
- If amount is 0, the answer is 0 because no coins are needed.
- The same denomination can be used any number of times.

Input format: the first line contains n, the number of denominations. The second line contains the n coin values separated by spaces. The third line contains amount.

Output format: print a single integer, the minimum number of coins, or -1 if the amount cannot be formed.

## Examples

**Example 1**

```
Input:  coins = [1,2,5], amount = 11
Output: 3
```

11 = 5 + 5 + 1, which uses 3 coins. No combination with 2 coins reaches 11 because the largest coin is 5.
**Example 2**

```
Input:  coins = [2], amount = 3
Output: -1
```

Every sum made from coins of value 2 is even, so the odd amount 3 can never be formed.

## Constraints

- `1 <= coins.length <= 12`
- `1 <= coins[i] <= 2^31 - 1`
- `0 <= amount <= 10^4`

## Hints

<details><summary>Hint 1</summary>

dp[0] = 0.

</details>

<details><summary>Hint 2</summary>

dp[a] = 1 + min over every usable coin c of dp[a-c].

</details>

<details><summary>Hint 3</summary>

Use a large sentinel (infinity) for unreachable amounts, reporting -1 at the end if still unreachable.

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
1 2 5
11
```

Expected output:

```
3
```

