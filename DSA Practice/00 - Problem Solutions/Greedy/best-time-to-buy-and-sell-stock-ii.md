# Best Time to Buy and Sell Stock II

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: greedy, array, dynamic-programming · Category: Greedy

> Brute force to optimized: recursively simulating transactions versus directly summing every positive consecutive-day price difference.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/best-time-to-buy-and-sell-stock-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/best-time-to-buy-and-sell-stock-ii

## 1. Problem Statement

**Problem Summary:** Given an array prices where prices[i] is the price of a stock on day i, you may buy and sell the stock any number of times, but you must sell before buying again (only one share held at a time). Return the MAXIMUM total profit achievable.

![](../images/best-time-to-buy-and-sell-stock-ii/1785426134458-326179800.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | prices, an array of daily stock prices |
| Output | Maximum total profit from any number of buy-sell transactions |
| Goal | Compute this in a single pass, without explicitly simulating trades |
| Constraints | 1 <= prices.length <= 3*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Unlimited transactions, maximize total profit" | The total achievable profit equals the sum of every consecutive day-to-day price increase |
| "Buy low, sell high, repeatedly" | Capture every single upward price movement, since selling right before any dip and re-buying right after captures the same total gain as any more complex multi-day hold |

---

## 3. Understand the Problem

Since there is no limit on the number of transactions, the maximum achievable profit is exactly the sum of every day-to-day price INCREASE, since each such increase represents "buying the day before and selling the day of" a price rise, and unlimited transactions mean every single such rise can be captured independently.

> **Analogy: Capturing Every Uphill Stretch of a Hiking Trail's Elevation**
> 
> Picture a hiking trail's daily elevation readings, and wanting the total elevation GAINED by only ever moving during uphill stretches (never counting downhill loss). Summing every single day-to-day increase in elevation gives exactly this total gain, and the same logic applies to capturing stock profit across every upward price movement.

![](../images/best-time-to-buy-and-sell-stock-ii/1785426136488-34272940.png)

*The maximum profit equals the sum of every single consecutive day-to-day price increase*

---

## 4. Understand with Examples

### Example: prices = [7, 1, 5, 3, 6, 4]

Result: 7. Buy at 1, sell at 5 (profit 4); buy at 3, sell at 6 (profit 3); total 4+3=7, equal to the sum of every consecutive price increase.

---

## 5. How Should We Think?

Before trying to identify specific buy and sell days explicitly, notice that with unlimited transactions, the total achievable profit is mathematically identical to summing every day where the price went UP from the previous day, since any longer hold can be decomposed into consecutive daily buy-sell pairs with the same total gain.

> 💡 **Building the Intuition**
> 
> Observation 1: If price goes up on some day, that increase can always be captured by buying the day before and selling that day, an achievable transaction under the "sell before buying again" rule.  
>   
> Observation 2: If a longer upward run occurs (prices strictly increasing for several days), capturing it as ONE buy-at-start, sell-at-end transaction gives the exact same total profit as capturing EACH day's individual increase separately (buy, sell, immediately rebuy, sell again, etc.), since the sum telescopes to the same total.  
>   
> Observation 3: Since unlimited transactions are allowed, there is no cost or limitation to capturing every single day-to-day increase independently.  
>   
> Observation 4: Therefore, the maximum total profit is simply the sum of prices[i] - prices[i-1] for every i where this difference is positive.

This leads to a single pass: sum prices[i] - prices[i-1] for every consecutive day pair where the price increased, giving the maximum total profit directly.

---

## 6. Brute Force Solution

Recursively try every possible set of non-overlapping buy-sell transaction pairs, tracking the maximum total profit achievable.

### Step by step algorithm

- From the current day, either skip it (move to the next day) or buy on this day, then recursively find the best day to sell afterward.
- After selling, recursively consider further transactions from the day after selling.
- Track the maximum total profit across all valid sequences of transactions.

**python**

```python
def max_profit_brute(prices):
    n = len(prices)

    def helper(day, holding):
        if day == n:
            return 0
        skip = helper(day + 1, holding)                      # do nothing today
        if holding:
            sell = prices[day] + helper(day + 1, False)         # sell today
            return max(skip, sell)
        else:
            buy = -prices[day] + helper(day + 1, True)           # buy today
            return max(skip, buy)

    return helper(0, False)
```

**java**

```java
// Conceptually: recursively try, for every day, either skipping it or
// buying/selling (depending on whether currently holding), exploring every
// possible sequence of transactions. Correct, but exponential without
// memoization, and even with memoization is more complex than necessary
// given the simpler direct summation insight.
```

### Why the code is written this way

- Recursively trying every buy/sell/skip decision directly explores every possible trading strategy.
- This costs exponential time without memoization, far more complex than necessary given the direct summation shortcut available.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization (or O(n) with memoization on day and holding state, but still more complex than needed).  
> **Space:** O(n) recursion depth.

**Limitation:** recognizing that total profit equals the sum of all positive day-to-day differences reduces this to a single O(n) pass with no recursion or memoization needed at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why simulating transactions explicitly is unnecessary: any profitable multi-day hold can be decomposed into a sequence of single-day buy-sell-rebuy-sell operations with the identical total profit, since the gains telescope together.  
>   
> The direct summation insight: since unlimited transactions are allowed, this decomposition is always achievable without any cost or restriction, meaning the SUM of every single positive day-to-day price difference IS the maximum achievable profit.  
>   
> The single-pass implementation: simply iterate through consecutive day pairs, adding (prices[i] - prices[i-1]) to a running total whenever it is positive.  
>   
> The core idea: total profit is exactly the sum of all daily upward price movements, computable in one linear pass with no recursion.

In a single pass, for each consecutive pair of days, if the price increased, add that increase to a running total profit. Return the total.

---

## 9. Optimized Solution

### Dry run for prices = [7, 1, 5, 3, 6, 4]

| Day pair | Price change | Added to profit? |
|---|---|---|
| 7 -> 1 | -6 | no (decrease) |
| 1 -> 5 | +4 | yes, profit=4 |
| 5 -> 3 | -2 | no |
| 3 -> 6 | +3 | yes, profit=7 |
| 6 -> 4 | -2 | no |

![](../images/best-time-to-buy-and-sell-stock-ii/1785426139592-477428677.png)

*Sum every positive consecutive-day price increase in a single pass*

**python**

```python
def max_profit(prices):
    profit = 0
    for i in range(1, len(prices)):
        if prices[i] > prices[i - 1]:                    # capture this day's increase
            profit += prices[i] - prices[i - 1]
    return profit
```

**java**

```java
public class Main {
    static int maxProfit(int[] prices) {
        int profit = 0;
        for (int i = 1; i < prices.length; i++) {
            if (prices[i] > prices[i - 1]) {                    // capture this day's increase
                profit += prices[i] - prices[i - 1];
            }
        }
        return profit;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProfit(vector<int>& prices) {
    int profit = 0;
    for (int i = 1; i < (int)prices.size(); i++) {
        if (prices[i] > prices[i - 1]) {                        // capture this day's increase
            profit += prices[i] - prices[i - 1];
        }
    }
    return profit;
}
```

### Why This Works

Since transactions are unlimited and there is no restriction against immediately re-buying right after selling, every single day-to-day price increase can be captured independently, regardless of whether it is part of a longer upward run. Summing prices[i] - prices[i-1] whenever positive exactly reconstructs the total gain from every such increase, matching the maximum achievable profit from any valid trading strategy.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive transaction simulation | exponential (or O(n) with memoization) | O(n) recursion depth | Correct, but far more complex than necessary. |
| Sum of positive daily differences | O(n) | O(1) extra | The expected, simplest, most efficient solution. |

---

## 11. Key Takeaways

Best Time to Buy and Sell Stock II is a strong example of recognizing a mathematical equivalence (total profit equals the sum of all positive daily differences) that completely bypasses the need to simulate any actual trading decisions.

### Common Mistakes

- Trying to explicitly track buy and sell days, overcomplicating a problem that has a much simpler direct summation solution.
- Forgetting that unlimited transactions are what make this summation trick valid; this technique does NOT apply to the single-transaction version of the problem.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Prices strictly decreasing throughout | Returns 0, since no day-to-day increase ever occurs. |
| Prices strictly increasing throughout | Returns prices[last] - prices[first], as the sum of every daily increase telescopes to this. |

### Interview Tips

Explicitly proving the equivalence ("any multi-day hold's profit telescopes into the sum of its daily increases, and unlimited transactions let us capture every increase independently") is the key insight that should be stated clearly before writing the one-line solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"unlimited transactions, maximize total profit"**, think: sum every single positive day-to-day price increase directly.

### Interview Follow-up Questions

- How would this change with a transaction fee per trade (Best Time to Buy and Sell Stock with Transaction Fee)?
- How would you solve the single-transaction version (Best Time to Buy and Sell Stock I) differently, since this summation trick does not apply there?

### Pattern Connections

- Best Time to Buy and Sell Stock I, III, IV, and with Cooldown, a family of related problems each requiring a different technique depending on transaction limits.
- Any "unlimited repeated capture of favorable movements" problem, solvable via direct summation of favorable differences.

> **Complexity Summary**
> 
> Recursive transaction simulation is more complex than necessary; summing positive daily differences runs in O(n) time and O(1) space, the simplest and most efficient solution.

---

## 12. Final Summary

- **Pattern:** total profit under unlimited transactions equals the sum of every positive consecutive-day price difference.
- **Core Idea:** in a single pass, add prices[i] - prices[i-1] to a running total whenever it is positive.
- **Time:** exponential (or O(n) with memoization) for explicit transaction simulation, O(n) for the direct summation approach.
- **Space:** O(n) recursion depth versus O(1) extra.
- **Most Important Observation:** unlimited transactions let every single daily price increase be captured independently, making direct summation exactly equivalent to optimal trading.
- **Interview Difficulty:** a deceptively simple problem once the key mathematical equivalence is recognized.
- **One line memory trick:** sum every positive day-to-day price increase.

---

# Practice in the code editor

## Problem

You are given an integer array prices where prices[i] is the price of a given stock on the ith day.

On each day, you may decide to buy and/or sell the stock. You can only hold at most one share of the stock at any time. However, you can buy it then immediately sell it on the same day.

Find and return the maximum profit you can achieve.

There is no limit on the number of transactions, but because you can hold at most one share, you must sell before you buy again. If the price never rises, the best choice is to do nothing and the profit is 0. Every rise from one day to the next can be captured, so the answer equals the sum of all positive day to day price increases.

Input format: the first line contains an integer n, the number of days. The second line contains n space separated integers, the prices in day order.

Output format: print a single integer, the maximum total profit.

## Examples

**Example 1**

```
Input:  prices = [7,1,5,3,6,4]
Output: 7
```

Buy on day 2 (price = 1) and sell on day 3 (price = 5), profit = 5 - 1 = 4. Then buy on day 4 (price = 3) and sell on day 5 (price = 6), profit = 6 - 3 = 3. Total profit is 4 + 3 = 7.
**Example 2**

```
Input:  prices = [1,2,3,4,5]
Output: 4
```

Buy on day 1 (price = 1) and sell on day 5 (price = 5), profit = 5 - 1 = 4. Total profit is 4.

## Constraints

- `1 <= prices.length <= 3 * 10^4`
- `0 <= prices[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The maximum profit equals the sum of every positive consecutive-day price difference.

</details>

<details><summary>Hint 2</summary>

A single pass suffices, no need to track specific buy/sell days.

</details>

<details><summary>Hint 3</summary>

Add prices[i] - prices[i-1] to the total whenever it is positive.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> prices(n);
    for (int i = 0; i < n; i++) cin >> prices[i];

    // Write your solution here.
    // Print the maximum total profit.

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
        int[] prices = new int[n];
        for (int i = 0; i < n; i++) prices[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum total profit.
    }
}

```

**python**

```python
def main():
    n = int(input())
    prices = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum total profit.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const prices = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum total profit.

```

## Sample test cases

**Test 1**

Input:

```
6
7 1 5 3 6 4
```

Expected output:

```
7
```

