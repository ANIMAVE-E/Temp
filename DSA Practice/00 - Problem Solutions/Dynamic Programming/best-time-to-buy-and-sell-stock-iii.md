# Best Time to Buy and Sell Stock III

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: trying every pair of transaction intervals versus four rolling state variables in one linear pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/best-time-to-buy-and-sell-stock-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/best-time-to-buy-and-sell-stock-iii

## 1. Problem Statement

**Problem Summary:** Given daily stock prices, find the maximum profit achievable with AT MOST two transactions (a transaction is one buy followed by one sell; a new buy can only happen after the previous sell).

![](../images/best-time-to-buy-and-sell-stock-iii/1785433954916-870333235.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | prices array |
| Output | Maximum achievable profit using at most two transactions |
| Key Insight | Track four running profit states in a single pass: after the first buy, after the first sell, after the second buy, after the second sell |
| Constraints | Up to 10^5 days |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "At most k transactions" (here, k=2, a small fixed number) | A finite-state DP tracking a small, fixed number of running "best profit so far" states, one pair of buy/sell per allowed transaction, all updated together in a single linear pass |

---

## 3. Understand the Problem

With at most two transactions allowed, four running quantities fully capture every relevant possibility at each day: the best profit achievable if currently holding after a FIRST buy, the best profit after completing a FIRST sell, the best profit after a SECOND buy (using proceeds from the first sell), and the best profit after a SECOND sell. Each of these updates using the PREVIOUS day's values of the state just before it in this chain.

> **Analogy: Tracking Best-Case Profit Through Two Sequential Trades, Updated Daily**
> 
> Picture a trader allowed at most two separate buy-then-sell trades, tracking four running best-profit figures day by day: after a first purchase, after cashing out the first trade, after reinvesting into a second purchase, and after cashing out the second trade, each depending on the previous stage's best value from the day before.

![](../images/best-time-to-buy-and-sell-stock-iii/1785433958831-687953269.png)

*Four running states (buy1, sell1, buy2, sell2), each updated once per day from the previous day's values*

---

## 4. Understand with Examples

### Example: prices = [3, 3, 5, 0, 0, 3, 1, 4]

Maximum profit = 6 (buy at 0, sell at 3, then buy at 1, sell at 4).

### Example: prices = [1, 2, 3, 4, 5]

Maximum profit = 4 (a single transaction, buy at 1, sell at 5, is already optimal, since a second transaction offers nothing extra here).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: buy1 tracks the best (most negative cost, i.e., highest achievable) profit if a first share is currently held, updated as max(buy1, -price) (buying today, or continuing to hold from a better earlier buy).  
>   
> Observation 2: sell1 tracks the best profit after completing exactly one sell, updated as max(sell1, buy1 + price) (selling today using the best first-buy so far, or keeping a previous sell).  
>   
> Observation 3: buy2 tracks the best profit if a SECOND share is currently held, funded using proceeds from having ALREADY completed the first sell, updated as max(buy2, sell1 - price).  
>   
> Observation 4: sell2 tracks the best profit after completing a second sell, updated as max(sell2, buy2 + price), and this is the final answer, since ending with an unsold share is never better than having already cashed out when prices are fully known in advance.

This leads to four rolling variables (buy1, sell1, buy2, sell2), each updated once per day in that exact dependency order.

---

## 6. Brute Force Solution

Conceptually, try every pair of non-overlapping buy-sell interval combinations directly, computing the total profit for each combination and keeping the best.

**python**

```python
# Conceptually: try every possible pair of non-overlapping (buy, sell)
# interval combinations directly, computing the combined profit for each
# pair and keeping the best found. Correct, but checking all O(n^2)
# single-transaction intervals combined pairwise costs O(n^4) or worse,
# far too slow for n up to 10^5.
```

**java**

```java
// Conceptually: try every pair of non-overlapping buy-sell interval
// combinations directly, computing combined profit for each. Correct,
// but this costs O(n^4) or worse, far too slow for large inputs.
```

### Why the code is written this way

- Trying every pair of transaction intervals directly implements the definition of "at most two transactions" literally.
- This costs O(n to the 4th power) or worse, utterly infeasible for up to 10^5 days; four rolling variables updated in one linear pass solve this in O(n) instead.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n to the 4th power) or worse, trying every pair of intervals.  
> **Space:** O(1) extra per candidate pair checked.

**Limitation:** four rolling variables, updated together in dependency order each day, capture the same information in a single O(n) pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize buy1 and buy2 to negative infinity (no shares held yet), sell1 and sell2 to 0 (no profit yet). For each day's price, update IN THIS EXACT ORDER: buy1 = max(buy1, -price); sell1 = max(sell1, buy1 + price); buy2 = max(buy2, sell1 - price); sell2 = max(sell2, buy2 + price). Updating in this order (buy1, then sell1, then buy2, then sell2) ensures each uses the CORRECT, appropriately timed value of the state it depends on within the same day's pass. The final answer is sell2.

Use four rolling variables, updated in dependency order (buy1, sell1, buy2, sell2) once per day.

---

## 9. Optimized Solution

### Dry run for prices = [3, 3, 5, 0, 0, 3, 1, 4]

| Day price | buy1, sell1, buy2, sell2 after |
|---|---|
| 3 | -3, 0, -3, 0 |
| 3 | -3, 0, -3, 0 |
| 5 | -3, 2, -3, 2 |
| 0 | 0, 2, 2, 2 |
| 0 | 0, 2, 2, 2 |
| 3 | 0, 3, 2, 5 |
| 1 | 0, 3, 2, 5 |
| 4 (final) | 0, 4, 3, 6, answer is sell2 = 6 |

**python**

```python
def max_profit(prices):
    buy1 = buy2 = float('-inf')
    sell1 = sell2 = 0
    for price in prices:
        buy1 = max(buy1, -price)                             # best cost of the first buy
        sell1 = max(sell1, buy1 + price)                       # best profit after the first sell
        buy2 = max(buy2, sell1 - price)                          # best net cost of the second buy
        sell2 = max(sell2, buy2 + price)                           # best profit after the second sell
    return sell2
```

**java**

```java
public class Main {
    static int maxProfit(int[] prices) {
        int buy1 = Integer.MIN_VALUE, buy2 = Integer.MIN_VALUE;
        int sell1 = 0, sell2 = 0;
        for (int price : prices) {
            buy1 = Math.max(buy1, -price);                             // best cost of the first buy
            sell1 = Math.max(sell1, buy1 + price);                       // best profit after the first sell
            buy2 = Math.max(buy2, sell1 - price);                          // best net cost of the second buy
            sell2 = Math.max(sell2, buy2 + price);                           // best profit after the second sell
        }
        return sell2;
    }
}
```

**cpp**

```cpp
int maxProfit(vector<int>& prices) {
    long buy1 = LONG_MIN, buy2 = LONG_MIN, sell1 = 0, sell2 = 0;
    for (int price : prices) {
        buy1 = max(buy1, -(long)price);                                  // best cost of the first buy
        sell1 = max(sell1, buy1 + price);                                  // best profit after the first sell
        buy2 = max(buy2, sell1 - price);                                     // best net cost of the second buy
        sell2 = max(sell2, buy2 + price);                                      // best profit after the second sell
    }
    return (int) sell2;
}
```

### Why This Works

Updating the four states IN ORDER (buy1, sell1, buy2, sell2) within the SAME day's pass correctly threads dependencies: sell1's update uses the value of buy1 that ALREADY reflects today's price (allowing a same-day buy-then-sell, which is valid since both operations use today's single price value consistently), and similarly buy2 correctly builds on sell1, and sell2 on buy2, all within one single linear scan, without ever needing to consider explicit transaction intervals.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every pair of transaction intervals | O(n^4) or worse | O(1) extra per pair | Correct, but utterly infeasible. |
| Four rolling variables, one linear pass | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Best Time to Buy and Sell Stock III generalizes the single-transaction stock problem to a small, fixed chain of states, each depending cleanly on the one before it.

### Common Mistakes

- Updating the four states in the WRONG order (for instance, computing buy2 before sell1 has been updated for the current day), breaking the intended same-day dependency chain.
- Forgetting that ending in a "buy" state (holding an unsold share) is never optimal when all prices are known in advance, so the answer is always sell2, not a maximum involving buy2.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Prices are strictly decreasing throughout | No profitable transaction exists, the answer is 0. |
| Only one profitable transaction is ever possible | The second transaction contributes nothing extra, and the answer equals the single-transaction result. |

### Interview Tips

Explicitly stating "update the four states in dependency order within the same pass, allowing same-day chaining" clarifies exactly why the order of updates matters here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"at most k transactions" with a small fixed k**, think: a chain of 2k rolling state variables, updated together in dependency order each day.

### Interview Follow-up Questions

- How would you generalize this to "at most k transactions" for an arbitrary k, using an array of 2k rolling variables or a small DP table instead of exactly four named variables?

### Pattern Connections

- Best Time to Buy and Sell Stock IV, the direct generalization of this exact technique to an arbitrary transaction limit k.

> **Complexity Summary**
> 
> The brute force interval-pair search costs O(n^4) or worse; the four-rolling-variable approach costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** a small, fixed chain of rolling state variables, each updated in dependency order within a single pass.
- **Core Idea:** track buy1, sell1, buy2, sell2, updating each once per day using the appropriately ordered previous states.
- **Time:** O(n^4) or worse for the brute force, O(n) for the rolling-variable approach.
- **Space:** O(1) extra per candidate pair for the brute force, O(1) extra overall for the rolling-variable approach.
- **Most Important Observation:** updating states in the correct dependency order within the same pass allows valid same-day chaining.
- **Interview Difficulty:** a well-known, moderately tricky hard-tier DP problem.
- **One line memory trick:** buy1, sell1, buy2, sell2, updated in that exact order.

---

# Practice in the code editor

## Problem

You are given an array prices where prices[i] is the price of a given stock on the ith day.

Find the maximum profit you can achieve. You may complete at most two transactions.

Note: You may not engage in multiple transactions simultaneously (i.e., you must sell the stock before you buy again).

A transaction is one buy followed later by one sell of a single share. You may also complete just one transaction, or none at all, in which case the profit is 0. The second transaction can only start after the first one has been completed, so the two transactions never overlap.

Input format: the first line contains an integer n, the number of days. The second line contains n space separated integers, the prices in day order.

Output format: print a single integer, the maximum profit with at most two transactions.

## Examples

**Example 1**

```
Input:  prices = [3,3,5,0,0,3,1,4]
Output: 6
```

Buy on day 4 (price = 0) and sell on day 6 (price = 3), profit = 3 - 0 = 3. Then buy on day 7 (price = 1) and sell on day 8 (price = 4), profit = 4 - 1 = 3. Total profit is 6.
**Example 2**

```
Input:  prices = [1,2,3,4,5]
Output: 4
```

Buy on day 1 (price = 1) and sell on day 5 (price = 5), profit = 5 - 1 = 4. Note that you cannot buy on day 1, buy on day 2 and sell them later, as you are engaging multiple transactions at the same time. You must sell before buying again.

## Constraints

- `1 <= prices.length <= 10^5`
- `0 <= prices[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Track four rolling states: buy1, sell1, buy2, sell2.

</details>

<details><summary>Hint 2</summary>

Update them in that exact order within the same day's pass.

</details>

<details><summary>Hint 3</summary>

The final answer is sell2, since ending unsold is never optimal.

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
8
3 3 5 0 0 3 1 4
```

Expected output:

```
6
```

