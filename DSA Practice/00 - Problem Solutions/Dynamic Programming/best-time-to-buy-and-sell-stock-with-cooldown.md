# Best Time to Buy and Sell Stock with Cooldown

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: recursive exploration of buy/sell/rest actions versus three rolling finite-state variables.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/best-time-to-buy-and-sell-stock-with-cooldown  
Code editor: https://algorithmxlr8.io/solve-dsa/best-time-to-buy-and-sell-stock-with-cooldown

## 1. Problem Statement

**Problem Summary:** Given daily stock prices, find the maximum profit achievable with unlimited buy and sell transactions, where after selling, a 1-day cooldown must pass before buying again (and only one share can be held at a time).

![](../images/best-time-to-buy-and-sell-stock-with-cooldown/1785433528387-314805932.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | prices array |
| Output | Maximum achievable profit with the cooldown restriction |
| Key Insight | Track three states per day: currently holding a share, just sold (in cooldown), or resting (free to buy) |
| Constraints | Up to 5000 days |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Unlimited transactions with a cooldown restriction after selling" | A finite-state DP: track a small number of possible states per day (holding, just sold, resting), each built from the previous day's states |

---

## 3. Understand the Problem

At the end of any given day, exactly one of three states applies: currently HOLDING a share (bought at some point, not yet sold), just SOLD today (in the mandatory 1-day cooldown, cannot buy tomorrow), or RESTING (not holding, and free to buy). Each state's best achievable profit can be computed from yesterday's states: holding today either continues from yesterday's holding, or is a fresh buy from yesterday's resting state (never from just-sold, due to the cooldown); just-sold today comes from yesterday's holding plus today's price; resting today is the better of yesterday's resting or yesterday's just-sold (the cooldown day has passed).

> **Analogy: A Trader Who Must Rest One Day After Every Sale**
> 
> Picture a trader tracking their best profit under three possible situations each day: currently holding stock, having JUST sold (forced to sit out tomorrow), or freely resting (able to buy). Each day's best profit in every situation is built directly from yesterday's best profits in the appropriate situations.

![](../images/best-time-to-buy-and-sell-stock-with-cooldown/1785433530529-444210814.png)

*Three states per day (holding, just sold, resting), each built from yesterday's states*

---

## 4. Understand with Examples

### Example: prices = [1, 2, 3, 0, 2]

Maximum profit = 3 (buy at price 1, sell at price 2, profit 1; cooldown one day; buy at price 0, sell at price 2, profit 2; total profit 3).

### Example: prices = [1]

Maximum profit = 0 (a single day, no transaction possible).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: On any given day, being in the HOLDING state means either continuing to hold from yesterday, or freshly buying today (only possible if yesterday was RESTING, never right after a sale, due to cooldown).  
>   
> Observation 2: Being in the JUST_SOLD state today means selling today, which requires having been HOLDING yesterday, adding today's price to yesterday's holding profit.  
>   
> Observation 3: Being in the RESTING state today means NOT holding and NOT just having sold, so it takes the better of yesterday's RESTING or yesterday's JUST_SOLD (the cooldown from an even earlier sale has already passed).  
>   
> Observation 4: The final answer is the better of ending in JUST_SOLD or RESTING (ending while still HOLDING would mean an unsold share, never optimal since prices are known in advance).

This leads to three rolling variables (hold, sold, rest), updated together each day from the previous day's values.

---

## 6. Brute Force Solution

Recursively try buying, selling, or doing nothing on every day, tracking whether a cooldown is currently in effect, without memoization.

**python**

```python
def max_profit_brute(prices, day, holding, cooldown):
    if day == len(prices):
        return 0
    best = max_profit_brute(prices, day + 1, holding, False)      # do nothing today
    if holding:
        best = max(best, prices[day] + max_profit_brute(prices, day + 1, False, True))    # sell today
    elif not cooldown:
        best = max(best, -prices[day] + max_profit_brute(prices, day + 1, True, False))    # buy today
    return best
```

**java**

```java
// Conceptually: recursively try buying, selling, or resting on every
// day, tracking whether a cooldown is in effect, without memoization.
// Correct, but recomputes the same (day, holding, cooldown) states
// repeatedly across branches, costing exponential time.
```

### Why the code is written this way

- Recursively trying every action per day directly implements the definition.
- This recomputes the same (day, holding, cooldown) states repeatedly across branches, costing exponential time; three rolling variables reuse yesterday's computed states directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to n) without memoization.  
> **Space:** O(n) recursion depth.

**Limitation:** three rolling variables, updated once per day, compute the same answer using O(1) extra space and O(n) time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize hold = negative infinity (cannot be holding before any day passes), sold = 0, rest = 0. For each day's price: compute the new sold as the OLD hold plus today's price (selling today); update hold to the better of its own previous value (keep holding) or the OLD rest minus today's price (buy today); update rest to the better of its own previous value or the OLD sold (yesterday's cooldown has now passed). Careful: use the values from BEFORE this day's updates when computing each new state, since they all depend on YESTERDAY's values simultaneously. The final answer is the larger of sold and rest.

Use three rolling variables (hold, sold, rest), each day's new values computed from yesterday's values.

---

## 9. Optimized Solution

### Dry run for prices = [1, 2, 3, 0, 2]

| Day price | hold, sold, rest after |
|---|---|
| 1 | -1, 0, 0 |
| 2 | 0, 1, 0 |
| 3 | 0, 3, 1 |
| 0 | 1, 0, 3 |
| 2 (final) | 1, 3, 3, answer = max(3,3) = 3 |

**python**

```python
def max_profit(prices):
    hold, sold, rest = float('-inf'), 0, 0
    for price in prices:
        prev_sold = sold
        sold = hold + price                                    # sell today, using YESTERDAY's hold
        hold = max(hold, rest - price)                           # keep holding, or buy using YESTERDAY's rest
        rest = max(rest, prev_sold)                                # stay resting, or cooldown just ended
    return max(sold, rest)
```

**java**

```java
public class Main {
    static int maxProfit(int[] prices) {
        int hold = Integer.MIN_VALUE, sold = 0, rest = 0;
        for (int price : prices) {
            int prevSold = sold;
            sold = hold + price;                                      // sell today, using YESTERDAY's hold
            hold = Math.max(hold, rest - price);                        // keep holding, or buy using YESTERDAY's rest
            rest = Math.max(rest, prevSold);                              // stay resting, or cooldown just ended
        }
        return Math.max(sold, rest);
    }
}
```

**cpp**

```cpp
int maxProfit(vector<int>& prices) {
    long hold = INT_MIN, sold = 0, rest = 0;
    for (int price : prices) {
        long prevSold = sold;
        sold = hold + price;                                          // sell today, using YESTERDAY's hold
        hold = max(hold, rest - price);                                 // keep holding, or buy using YESTERDAY's rest
        rest = max(rest, prevSold);                                       // stay resting, or cooldown just ended
    }
    return (int) max(sold, rest);
}
```

### Why This Works

Carefully using each state's value from BEFORE the current day's updates (saving prevSold before overwriting it, and using the still-unmodified hold and rest for this day's sold and hold updates respectively) correctly ensures every day's three new states are built purely from YESTERDAY's states, exactly matching the intended recurrence; since holding profit starts at negative infinity, buying is naturally disallowed until a legitimate first purchase.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try every action, no memoization | O(2^n) | O(n) recursion depth | Correct, but exponential. |
| Three rolling variables (hold, sold, rest) | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Best Time to Buy and Sell Stock with Cooldown is a finite-state machine DP problem: a small fixed number of states per day, each built cleanly from yesterday's states.

### Common Mistakes

- Using an ALREADY-UPDATED state value (from earlier in the same day's update) instead of yesterday's value, corrupting the simultaneous update.
- Forgetting the cooldown means buying can only happen from the RESTING state, never directly from JUST_SOLD.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single day | No transaction possible, profit is 0. |
| Strictly decreasing prices | No profitable transaction exists, profit is 0. |

### Interview Tips

Explicitly stating "three states per day, each built purely from yesterday's states, carefully avoiding using an already-updated value" heads off the most common bug in this pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"unlimited transactions with a cooldown restriction"**, think: a finite-state DP tracking holding, just-sold, and resting states per day.

### Interview Follow-up Questions

- How would this change if there were also a transaction FEE per sale, in addition to (or instead of) the cooldown?

### Pattern Connections

- Best Time to Buy and Sell Stock with Transaction Fee, a closely related finite-state DP variant.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^n); the three-rolling-variable finite-state DP costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** finite-state machine dynamic programming with a small fixed number of states per day.
- **Core Idea:** track holding, just-sold, and resting states, each day's values built from yesterday's values simultaneously.
- **Time:** O(2^n) for the brute force, O(n) for the DP approach.
- **Space:** O(n) recursion depth for the brute force, O(1) extra for the DP approach.
- **Most Important Observation:** buying can only happen from the resting state, never directly after selling (the cooldown).
- **Interview Difficulty:** a well-known, moderately tricky medium-level DP problem.
- **One line memory trick:** hold, sold, rest, each built from yesterday.

---

# Practice in the code editor

## Problem

You are given an array prices where prices[i] is the price of a given stock on the ith day.

Find the maximum profit you can achieve. You may complete as many transactions as you like (i.e., buy one and sell one share of the stock multiple times) with the following restrictions:

- After you sell your stock, you cannot buy stock on the next day (i.e., cooldown one day).

Note: You may not engage in multiple transactions simultaneously (i.e., you must sell the stock before you buy again).

So on each day you either buy (only if you hold nothing and did not sell yesterday), sell (only if you hold a share), or do nothing. Doing nothing at all is allowed, so the answer is never negative.

Input format: the first line contains an integer n, the number of days. The second line contains n space separated integers, the prices in day order.

Output format: print a single integer, the maximum profit.

## Examples

**Example 1**

```
Input:  prices = [1,2,3,0,2]
Output: 3
```

transactions = [buy, sell, cooldown, buy, sell]: buy at 1 and sell at 2 (profit 1), cool down on day 3, buy at 0 on day 4 and sell at 2 on day 5 (profit 2). Total profit is 3.
**Example 2**

```
Input:  prices = [1]
Output: 0
```

With a single day there is no way to buy and then sell, so the profit is 0.

## Constraints

- `1 <= prices.length <= 5000`
- `0 <= prices[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Track three states per day: holding, just sold (cooldown), resting (free to buy).

</details>

<details><summary>Hint 2</summary>

Each day's new states are built from YESTERDAY's states, computed simultaneously.

</details>

<details><summary>Hint 3</summary>

Buying can only happen from the resting state, never right after selling.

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
1 2 3 0 2
```

Expected output:

```
3
```

