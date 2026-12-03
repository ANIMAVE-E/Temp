# Introduction to State Machine DP

*Dynamic Programming › State Machine DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-state-machine

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-state-machine-64bf5a92cad6a3a8599c.mp4)

[![Video lesson](images/dp-state-machine/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-state-machine-64bf5a92cad6a3a8599c.mp4)

## Introduction

**State machine DP** is dynamic programming where you keep one best answer for every **state** at every step. A state is a short label for your situation at that moment, such as holding a stock or not holding one.

Think of a traffic light. At any moment it shows exactly one colour, and a fixed rule decides which colour comes next. Your solution works the same way. On each day it sits in one state, and each choice you make moves it to the next state.

The stock buy and sell problems are the classic interview examples. Rules like a cooldown day or a limit on trades look hard at first. Here they simply become extra states, and the same small loop solves all of them in O(n).

By the end of this doc you will be able to draw the states of a problem and turn that picture into working DP code.

![Prices 7, 1, 5, 3, 6, 4 for days 0 to 5. The best plan is not holding on day 0, holding after buying at 1, not holding after selling at 5, holding after buying at 3 and not holding after selling at 6. Profit is 7](images/dp-state-machine/01-overview-8f5e6175.png)

*Blue days are buys and red days are sells. The plan earns (5 − 1) + (6 − 3) = 7.*

## 1. The Problem It Solves

Here is the problem we will use through most of this doc. You get `prices = [7, 1, 5, 3, 6, 4]`, where `prices[i]` is the price of one share on day `i`. You may buy and sell as many times as you like, but you can hold at most one share at a time. Find the **maximum profit**.

One **transaction** is one buy followed by one sell. The best plan here is to buy at 1 and sell at 5. Then buy at 3 and sell at 6. The profit is 4 + 3 = **7**.

### The Naive Way

Every day you make a choice. With no share you can buy or rest. With a share you can sell or rest. To **rest** means you do nothing that day.

The naive way tries every possible sequence of choices. It follows each one to the last day and keeps the best profit.

![Choice tree from day 0 at price 7. Buying gives profit −7 and resting gives 0. On day 1 at price 1 each branch splits again into profits −6, −7, −1 and 0](images/dp-state-machine/02-naive-tree-a4c97db1.png)

*Day 0 and day 1 already give 4 paths. Every new day doubles them.*

### Why the Naive Way Is Slow

Each day has 2 choices. So n days give up to 2ⁿ paths, which is **O(2ⁿ)** time. For just 30 days that is over a billion paths.

Most of that work is wasted. Look at the tree again. The path that buys at 7 and rests ends day 1 holding a share with profit −7. The path that rests and then buys at 1 also ends day 1 holding a share, with profit −1. Only the better one can ever matter.

## 2. The Core Idea

Two paths that end the same day in the same situation have exactly the same choices from then on. The future does not care how you got there. It only cares whether you hold a share and how much profit you have.

So for each day we keep just **one number per state**, the best profit that reaches it. `dp[i][0]` is the best profit at the end of day i with no share. `dp[i][1]` is the best profit at the end of day i while holding one share.

Profit here means the money you have gained so far. Paying for a share makes it go down. It comes back up when you sell.

![Yesterday's two states, not holding and holding, feed today's two states. Rest keeps a state, sell goes from holding to not holding and adds the price, buy goes from not holding to holding and subtracts the price](images/dp-state-machine/03-core-idea-b5b15efb.png)

*Each state today comes from yesterday's states through one choice.*

Each value today needs only yesterday's two values and today's price. That is two small comparisons per day instead of a tree that doubles.

> 💡 **Keep the best value for every state at every step.** Today's values are built only from yesterday's values and one choice.

Why is it safe to drop the weaker paths? Two paths in the same state on the same day face the same future. The one with less profit can never finish ahead of the other. Throwing it away loses nothing.

## 3. States and Transitions

A **state machine** is a system that is always in exactly one of a fixed set of states. A choice or an event moves it from one state to another. That move is called a **transition**.

The stock problem has two states.

- **State 0**: you hold no share, so you may buy.
- **State 1**: you hold one share, so you may sell.

![State 0 not holding and state 1 holding. Buy moves from state 0 to state 1 and subtracts the price. Sell moves from state 1 to state 0 and adds the price. Rest keeps you in the same state](images/dp-state-machine/04-machine-e3979698.png)

*Two states and the choices that move between them.*

Every arrow carries a gain or a cost. Buying subtracts today's price. Selling adds today's price. Resting changes nothing.

| From | Choice | To | Profit change |
|---|---|---|---|
| State 0 | rest | State 0 | + 0 |
| State 0 | buy | State 1 | − `prices[i]` |
| State 1 | rest | State 1 | + 0 |
| State 1 | sell | State 0 | + `prices[i]` |

> **Note:** Draw the states and arrows before you write any code. An arrow missing from the picture will also be missing from your recurrence.

## 4. From Diagram to Recurrence

A **recurrence** is a formula that builds today's values from yesterday's values. You read it straight off the picture. For each state, look at every arrow that ends in it and take the best one.

### Arrows Into State 0

Two arrows end in state 0. Either you had no share yesterday and rested, or you held a share and sold it today.

`dp[i][0] = max(dp[i − 1][0], dp[i − 1][1] + prices[i])`

### Arrows Into State 1

Two arrows end in state 1. Either you held a share yesterday and rested, or you had no share and bought one today.

`dp[i][1] = max(dp[i − 1][1], dp[i − 1][0] − prices[i])`

### Base Case

Day 0 has no yesterday. With no share your profit is 0. Holding a share on day 0 means you bought it at `prices[0]`, so the profit is −7 in our example.

So `dp[0][0] = 0` and `dp[0][1] = −prices[0]`.

### Where the Answer Is

The answer is `dp[n − 1][0]`. Ending the last day with a share is never better. You paid for it and never got that money back.

> 💡 **For every state, take the max over all arrows that end in it.** Each arrow is one term inside the max.

## 5. Step by Step Example

Let us fill the table for `prices = [7, 1, 5, 3, 6, 4]`. For each day we work out two numbers. **Not holding** is `dp[i][0]` and **holding** is `dp[i][1]`.

### Start on Day 0

Not holding is 0. Holding means we bought at 7, so it is −7.

### Day 1 at Price 1

Not holding: resting gives 0 and selling gives −7 + 1 = −6. The best is 0.

Holding: resting gives −7 and buying gives 0 − 1 = −1. The best is −1. Buying at 1 beats the old buy at 7.

![Day 0 not holding 0 and holding −7 lead to day 1. Not holding: rest 0 or sell −7 + 1 = −6, best 0. Holding: buy 0 − 1 = −1 or rest −7, best −1](images/dp-state-machine/05-day-1-3b8ae132.png)

*Day 1: the cheaper buy at 1 replaces the buy at 7.*

### Day 2 at Price 5

Not holding: resting gives 0 and selling gives −1 + 5 = 4. The best is 4.

Holding: resting gives −1 and buying gives 0 − 5 = −5. The best stays −1.

![Day 1 not holding 0 and holding −1 lead to day 2. Not holding: rest 0 or sell −1 + 5 = 4, best 4. Holding: buy 0 − 5 = −5 or rest −1, best −1](images/dp-state-machine/06-day-2-1c2cb290.png)

*Day 2: selling at 5 makes not holding jump to 4.*

### Day 3 at Price 3

Not holding: resting gives 4 and selling gives −1 + 3 = 2. The best stays 4.

Holding: resting gives −1 and buying gives 4 − 3 = 1. The best is 1. This is the second buy, made after the first profit of 4.

### Day 4 at Price 6

Not holding: resting gives 4 and selling gives 1 + 6 = 7. The best is 7.

Holding: resting gives 1 and buying gives 4 − 6 = −2. The best stays 1.

![Day 3 not holding 4 and holding 1 lead to day 4. Not holding: rest 4 or sell 1 + 6 = 7, best 7. Holding: buy 4 − 6 = −2 or rest 1, best 1](images/dp-state-machine/07-day-4-7a4a7fb3.png)

*Day 4: selling at 6 gives 7, the final answer.*

### Day 5 at Price 4

Not holding: resting gives 7 and selling gives 1 + 4 = 5. The best stays 7.

Holding: resting gives 1 and buying gives 7 − 4 = 3. The best is 3, but nobody sells it later.

| Day | Price | Not holding | Holding | What changed |
|---|---|---|---|---|
| 0 | 7 | 0 | −7 | start |
| 1 | 1 | 0 | −1 | buy at 1 is cheaper |
| 2 | 5 | 4 | −1 | sell at 5 gives 4 |
| 3 | 3 | 4 | 1 | buy at 3 after profit 4 |
| 4 | 6 | 7 | 1 | sell at 6 gives 7 |
| 5 | 4 | 7 | 3 | nothing better to sell |

The answer is `dp[5][0]` = **7**. It matches the plan in the first picture.

Days 1 to 5 took 2 comparisons each. That is 10 comparisons in total, against up to 2⁶ = 64 paths for the naive way.

## 6. Adding a Cooldown State

Now add one rule. After you sell, you must wait one full day before you can buy again. That waiting day is called the **cooldown**. This is LeetCode 309.

Two states are no longer enough. Having no share right after a sale is not the same as having no share and being free to buy. So we split state 0 into two states.

- **State 0, ready**: no share, and you did not sell today. You may buy tomorrow.
- **State 1, holding**: you hold one share.
- **State 2, cooldown**: you sold today. Tomorrow you are not allowed to buy.

![Three states. Ready goes to holding by buying, holding goes to cooldown by selling and cooldown goes back to ready after waiting a day. Ready and holding can also rest](images/dp-state-machine/08-cooldown-machine-a9c1f2cd.png)

*The cooldown state sits between selling and the next buy.*

| From | Choice | To | Profit change |
|---|---|---|---|
| State 0 | rest | State 0 | + 0 |
| State 0 | buy | State 1 | − `prices[i]` |
| State 1 | rest | State 1 | + 0 |
| State 1 | sell | State 2 | + `prices[i]` |
| State 2 | wait | State 0 | + 0 |

### The Recurrence

We use the same rule as before. For each state, take the best arrow that ends in it.

- `dp[i][0] = max(dp[i − 1][0], dp[i − 1][2])`. You stayed ready, or yesterday's sale has cooled down.
- `dp[i][1] = max(dp[i − 1][1], dp[i − 1][0] − prices[i])`. You kept holding, or you were ready and bought today.
- `dp[i][2] = dp[i − 1][1] + prices[i]`. You can only sell if you were holding.

Notice that buying reads `dp[i − 1][0]` and never `dp[i − 1][2]`. That one detail is what enforces the cooldown.

### Base Case and Answer

On day 0, `dp[0][0] = 0` and `dp[0][1] = −prices[0]`. You cannot have sold on day 0. Still, `dp[0][2] = 0` is safe because that value only flows into state 0, which already holds 0.

The answer is `max(dp[n − 1][0], dp[n − 1][2])`. Both are the states without a share.

### Dry Run With Cooldown

Take `prices = [1, 2, 3, 0, 2]`. Each cell below uses the three formulas on the row above it.

| Day | Price | Ready | Holding | Cooldown |
|---|---|---|---|---|
| 0 | 1 | 0 | −1 | 0 |
| 1 | 2 | max(0, 0) = 0 | max(−1, 0 − 2) = −1 | −1 + 2 = 1 |
| 2 | 3 | max(0, 1) = 1 | max(−1, 0 − 3) = −1 | −1 + 3 = 2 |
| 3 | 0 | max(1, 2) = 2 | max(−1, 1 − 0) = 1 | −1 + 0 = −1 |
| 4 | 2 | max(2, −1) = 2 | max(1, 2 − 2) = 1 | 1 + 2 = 3 |

The answer is max(2, 3) = **3**.

Look at day 3. Holding becomes 1 by buying at 0 from the ready value 1 of day 2. That 1 is the profit from selling on day 1, which has now cooled down. The cooldown value 2 from day 2 cannot be used to buy on day 3, because that sale happened only one day earlier.

![Prices 1, 2, 3, 0, 2 for days 0 to 4. Buy on day 0, sell on day 1, cooldown on day 2, buy on day 3 and sell on day 4. Profit is 3](images/dp-state-machine/09-cooldown-trades-886b2a3f.png)

*Buy at 1, sell at 2, wait a day, buy at 0 and sell at 2 for a profit of 3.*

## 7. Adding a Transaction Limit

Another common twist is a limit. You may make **at most k transactions**. Now the state must also remember how many buys you have used. This is LeetCode 123 for k = 2 and LeetCode 188 for any k.

We count a transaction at the moment you buy. So a state is now a pair: whether you hold a share, and how many buys you have used so far.

![Chain of five states for k = 2. Buy and sell alternate. The buy count goes from 0 to 1 to 2 and the chain ends with no stock and 2 buys used](images/dp-state-machine/10-k-limit-44b239d7.png)

*With k = 2 the machine has room for two buys and two sells.*

### The Recurrence

`noStock[i][j]` is the best profit at the end of day i with no share and at most j buys used. `hold[i][j]` is the same while holding a share.

- `noStock[i][j] = max(noStock[i − 1][j], hold[i − 1][j] + prices[i])`. Selling keeps the buy count j.
- `hold[i][j] = max(hold[i − 1][j], noStock[i − 1][j − 1] − prices[i])`. Buying moves you from j − 1 buys to j buys.

On day 0 every `noStock[0][j]` is 0. For j ≥ 1 every `hold[0][j]` is `−prices[0]`. The answer is `noStock[n − 1][k]`.

For `prices = [3, 3, 5, 0, 0, 3, 1, 4]` and k = 2 the best plan is to buy at 0 and sell at 3. Then buy at 1 and sell at 4. The profit is 3 + 3 = **6**.

> **Note:** The code keeps only one row, `noStock[j]` and `hold[j]`. Its inner loop runs j from k down to 1. That way `hold[j]` and `noStock[j − 1]` still hold yesterday's values when they are read.

## 8. The General Recipe

Every state machine DP follows the same six steps. You have already done each of them for the stock problems.

- **Name the states.** Ask what you must remember about the past to make the next choice. For stocks it is whether you hold a share.
- **Draw the transitions.** Draw an arrow for every choice from every state. Write the cost or gain on each arrow.
- **Define dp[i][state].** It is the best result at step i while you are in that state.
- **Write the recurrence.** For each state, take the max or min over all arrows that end in it.
- **Set the base case.** Fill every state for step 0 by hand.
- **Read the answer.** Usually it is the best value among the allowed states at the last step.

### Saving Space

Each day reads only the day before it. So you can keep two small arrays, `prev` for yesterday and `curr` for today, instead of the whole table.

Space drops from O(n × states) to O(states). The cooldown code in the next section does exactly this.

> **Note:** Copy `curr` into `prev` only after all states of the day are done. If you overwrite `prev` too early, a state may read today's value where it needed yesterday's.

## 9. Code Implementation

`maxProfit` solves the two state problem with a full `dp` table. `maxProfitWithCooldown` solves the three state version with only `prev` and `curr`. `maxProfitWithKTransactions` allows at most k buys. The `main` function runs the three examples from this doc and prints 7, 3 and 6.

C# uses PascalCase names. Python uses snake_case names such as `max_profit` and `no_stock`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int maxProfit(const vector<int>& prices) {
    int n = prices.size();
    if (n == 0) {
        return 0;
    }
    vector<vector<int>> dp(n, vector<int>(2));
    dp[0][0] = 0;
    dp[0][1] = -prices[0];
    for (int i = 1; i < n; i++) {
        dp[i][0] = max(dp[i - 1][0], dp[i - 1][1] + prices[i]);
        dp[i][1] = max(dp[i - 1][1], dp[i - 1][0] - prices[i]);
    }
    return dp[n - 1][0];
}

int maxProfitWithCooldown(const vector<int>& prices) {
    int n = prices.size();
    if (n == 0) {
        return 0;
    }
    vector<int> prev(3), curr(3);
    prev[0] = 0;
    prev[1] = -prices[0];
    prev[2] = 0;
    for (int i = 1; i < n; i++) {
        curr[0] = max(prev[0], prev[2]);
        curr[1] = max(prev[1], prev[0] - prices[i]);
        curr[2] = prev[1] + prices[i];
        prev = curr;
    }
    return max(prev[0], prev[2]);
}

int maxProfitWithKTransactions(int k, const vector<int>& prices) {
    int n = prices.size();
    if (n == 0 || k == 0) {
        return 0;
    }
    vector<int> noStock(k + 1, 0);
    vector<int> hold(k + 1, -prices[0]);
    for (int i = 1; i < n; i++) {
        for (int j = k; j >= 1; j--) {
            noStock[j] = max(noStock[j], hold[j] + prices[i]);
            hold[j] = max(hold[j], noStock[j - 1] - prices[i]);
        }
    }
    return noStock[k];
}

int main() {
    vector<int> prices = {7, 1, 5, 3, 6, 4};
    cout << maxProfit(prices) << endl;
    vector<int> cooldownPrices = {1, 2, 3, 0, 2};
    cout << maxProfitWithCooldown(cooldownPrices) << endl;
    vector<int> limitPrices = {3, 3, 5, 0, 0, 3, 1, 4};
    cout << maxProfitWithKTransactions(2, limitPrices) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int maxProfit(int[] prices) {
        int n = prices.length;
        if (n == 0) {
            return 0;
        }
        int[][] dp = new int[n][2];
        dp[0][0] = 0;
        dp[0][1] = -prices[0];
        for (int i = 1; i < n; i++) {
            dp[i][0] = Math.max(dp[i - 1][0], dp[i - 1][1] + prices[i]);
            dp[i][1] = Math.max(dp[i - 1][1], dp[i - 1][0] - prices[i]);
        }
        return dp[n - 1][0];
    }

    static int maxProfitWithCooldown(int[] prices) {
        int n = prices.length;
        if (n == 0) {
            return 0;
        }
        int[] prev = new int[3];
        int[] curr = new int[3];
        prev[0] = 0;
        prev[1] = -prices[0];
        prev[2] = 0;
        for (int i = 1; i < n; i++) {
            curr[0] = Math.max(prev[0], prev[2]);
            curr[1] = Math.max(prev[1], prev[0] - prices[i]);
            curr[2] = prev[1] + prices[i];
            prev = curr.clone();
        }
        return Math.max(prev[0], prev[2]);
    }

    static int maxProfitWithKTransactions(int k, int[] prices) {
        int n = prices.length;
        if (n == 0 || k == 0) {
            return 0;
        }
        int[] noStock = new int[k + 1];
        int[] hold = new int[k + 1];
        java.util.Arrays.fill(hold, -prices[0]);
        for (int i = 1; i < n; i++) {
            for (int j = k; j >= 1; j--) {
                noStock[j] = Math.max(noStock[j], hold[j] + prices[i]);
                hold[j] = Math.max(hold[j], noStock[j - 1] - prices[i]);
            }
        }
        return noStock[k];
    }

    public static void main(String[] args) {
        int[] prices = {7, 1, 5, 3, 6, 4};
        System.out.println(maxProfit(prices));
        int[] cooldownPrices = {1, 2, 3, 0, 2};
        System.out.println(maxProfitWithCooldown(cooldownPrices));
        int[] limitPrices = {3, 3, 5, 0, 0, 3, 1, 4};
        System.out.println(maxProfitWithKTransactions(2, limitPrices));
    }
}

```

**python**

```python
def max_profit(prices):
    n = len(prices)
    if n == 0:
        return 0
    dp = [[0] * 2 for _ in range(n)]
    dp[0][0] = 0
    dp[0][1] = -prices[0]
    for i in range(1, n):
        dp[i][0] = max(dp[i - 1][0], dp[i - 1][1] + prices[i])
        dp[i][1] = max(dp[i - 1][1], dp[i - 1][0] - prices[i])
    return dp[n - 1][0]


def max_profit_with_cooldown(prices):
    n = len(prices)
    if n == 0:
        return 0
    prev = [0, 0, 0]
    curr = [0, 0, 0]
    prev[0] = 0
    prev[1] = -prices[0]
    prev[2] = 0
    for i in range(1, n):
        curr[0] = max(prev[0], prev[2])
        curr[1] = max(prev[1], prev[0] - prices[i])
        curr[2] = prev[1] + prices[i]
        prev = curr[:]
    return max(prev[0], prev[2])


def max_profit_with_k_transactions(k, prices):
    n = len(prices)
    if n == 0 or k == 0:
        return 0
    no_stock = [0] * (k + 1)
    hold = [-prices[0]] * (k + 1)
    for i in range(1, n):
        for j in range(k, 0, -1):
            no_stock[j] = max(no_stock[j], hold[j] + prices[i])
            hold[j] = max(hold[j], no_stock[j - 1] - prices[i])
    return no_stock[k]


if __name__ == "__main__":
    prices = [7, 1, 5, 3, 6, 4]
    print(max_profit(prices))
    cooldown_prices = [1, 2, 3, 0, 2]
    print(max_profit_with_cooldown(cooldown_prices))
    limit_prices = [3, 3, 5, 0, 0, 3, 1, 4]
    print(max_profit_with_k_transactions(2, limit_prices))

```

**csharp**

```csharp
using System;

public class Program
{
    static int MaxProfit(int[] prices)
    {
        int n = prices.Length;
        if (n == 0)
        {
            return 0;
        }
        int[,] dp = new int[n, 2];
        dp[0, 0] = 0;
        dp[0, 1] = -prices[0];
        for (int i = 1; i < n; i++)
        {
            dp[i, 0] = Math.Max(dp[i - 1, 0], dp[i - 1, 1] + prices[i]);
            dp[i, 1] = Math.Max(dp[i - 1, 1], dp[i - 1, 0] - prices[i]);
        }
        return dp[n - 1, 0];
    }

    static int MaxProfitWithCooldown(int[] prices)
    {
        int n = prices.Length;
        if (n == 0)
        {
            return 0;
        }
        int[] prev = new int[3];
        int[] curr = new int[3];
        prev[0] = 0;
        prev[1] = -prices[0];
        prev[2] = 0;
        for (int i = 1; i < n; i++)
        {
            curr[0] = Math.Max(prev[0], prev[2]);
            curr[1] = Math.Max(prev[1], prev[0] - prices[i]);
            curr[2] = prev[1] + prices[i];
            prev = (int[])curr.Clone();
        }
        return Math.Max(prev[0], prev[2]);
    }

    static int MaxProfitWithKTransactions(int k, int[] prices)
    {
        int n = prices.Length;
        if (n == 0 || k == 0)
        {
            return 0;
        }
        int[] noStock = new int[k + 1];
        int[] hold = new int[k + 1];
        for (int j = 0; j <= k; j++)
        {
            hold[j] = -prices[0];
        }
        for (int i = 1; i < n; i++)
        {
            for (int j = k; j >= 1; j--)
            {
                noStock[j] = Math.Max(noStock[j], hold[j] + prices[i]);
                hold[j] = Math.Max(hold[j], noStock[j - 1] - prices[i]);
            }
        }
        return noStock[k];
    }

    static void Main()
    {
        int[] prices = { 7, 1, 5, 3, 6, 4 };
        Console.WriteLine(MaxProfit(prices));
        int[] cooldownPrices = { 1, 2, 3, 0, 2 };
        Console.WriteLine(MaxProfitWithCooldown(cooldownPrices));
        int[] limitPrices = { 3, 3, 5, 0, 0, 3, 1, 4 };
        Console.WriteLine(MaxProfitWithKTransactions(2, limitPrices));
    }
}

```

**go**

```go
package main

import "fmt"

func maxProfit(prices []int) int {
	n := len(prices)
	if n == 0 {
		return 0
	}
	dp := make([][2]int, n)
	dp[0][0] = 0
	dp[0][1] = -prices[0]
	for i := 1; i < n; i++ {
		dp[i][0] = max(dp[i-1][0], dp[i-1][1]+prices[i])
		dp[i][1] = max(dp[i-1][1], dp[i-1][0]-prices[i])
	}
	return dp[n-1][0]
}

func maxProfitWithCooldown(prices []int) int {
	n := len(prices)
	if n == 0 {
		return 0
	}
	var prev, curr [3]int
	prev[0] = 0
	prev[1] = -prices[0]
	prev[2] = 0
	for i := 1; i < n; i++ {
		curr[0] = max(prev[0], prev[2])
		curr[1] = max(prev[1], prev[0]-prices[i])
		curr[2] = prev[1] + prices[i]
		prev = curr
	}
	return max(prev[0], prev[2])
}

func maxProfitWithKTransactions(k int, prices []int) int {
	n := len(prices)
	if n == 0 || k == 0 {
		return 0
	}
	noStock := make([]int, k+1)
	hold := make([]int, k+1)
	for j := range hold {
		hold[j] = -prices[0]
	}
	for i := 1; i < n; i++ {
		for j := k; j >= 1; j-- {
			noStock[j] = max(noStock[j], hold[j]+prices[i])
			hold[j] = max(hold[j], noStock[j-1]-prices[i])
		}
	}
	return noStock[k]
}

func main() {
	prices := []int{7, 1, 5, 3, 6, 4}
	fmt.Println(maxProfit(prices))
	cooldownPrices := []int{1, 2, 3, 0, 2}
	fmt.Println(maxProfitWithCooldown(cooldownPrices))
	limitPrices := []int{3, 3, 5, 0, 0, 3, 1, 4}
	fmt.Println(maxProfitWithKTransactions(2, limitPrices))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- `dp[0][1] = −prices[0]` is the base case. Holding on day 0 means you paid the first price.
- Inside each loop, every line takes the max over the arrows that end in one state. It is the state diagram written as code.
- In the cooldown version `curr[1]` buys from `prev[0]` only. Buying from `prev[2]` would break the cooldown rule.
- Copying `curr` into `prev` moves to the next day. Every language makes a real copy here, so the two arrays never share memory.
- In `maxProfitWithKTransactions` the inner loop goes from k down to 1. So `hold[j]` and `noStock[j − 1]` are still yesterday's values when they are read.
- Each function returns a state without a share: `dp[n − 1][0]`, `max(prev[0], prev[2])` and `noStock[k]`. An empty price list returns 0, and so does k = 0.

## 10. Time and Space Complexity

Every DP version visits each day once. For each day it does a fixed amount of work per state.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every choice | O(2ⁿ) | O(n) | paths double each day, recursion is n deep |
| Two states with a table | O(n) | O(n) | 2 values stored for each of n days |
| Cooldown with prev and curr | O(n) | O(1) | 3 values per day, only 2 rows kept |
| At most k transactions | O(n × k) | O(k) | 2k values per day, one row kept |

In general the time is O(n × number of states) when each state has only a few incoming arrows. With `prev` and `curr` the space is O(number of states).

The k version has 2k states, so it costs O(n × k) time. It still needs only O(k) space because it keeps one row.

## 11. Common Mistakes

These are the bugs beginners hit most often with state machine DP.

- **Too few states.** A single `dp[i]` for the best profit so far forgets whether you hold a share, so the next choice cannot be checked. Fix: list what the next choice depends on and make each case its own state.
- **Buying straight out of cooldown.** Using `dp[i − 1][2]` in the buy formula lets you buy the day after a sale. Fix: buy only from the ready state `dp[i − 1][0]`.
- **Wrong base case.** Setting holding on day 0 to 0 means you got a free share. Fix: start it at `−prices[0]`.
- **Mixing today and yesterday.** Updating state 0 and then reading the new value for state 1 on the same day breaks the recurrence. Fix: read from `prev` and write to `curr`. In the k version loop j downward.
- **Counting a transaction twice.** Using up one of the k transactions on the buy and again on the sell allows only k / 2 trades. Fix: count it once, on the buy.
- **Forgetting edge cases.** An empty price list or k = 0 must give profit 0. Fix: check them before the base case reads `prices[0]`.

## 12. When To Use It

Look for these signals in the problem statement.

- You walk through a sequence such as days or houses and make one choice at each step.
- What you may do next depends on what you did before. Holding a stock or having just robbed a house are examples.
- The rules mention a **cooldown**, a **fee**, a **limit** on actions or "no two in a row".
- Everything you need to remember about the past fits in a small fixed set of labels.

![Decision chart. If choices go step by step and a past choice limits the next one, use state machine DP with dpistate. If not limited, plain 1D DP is enough. If choices are not step by step, try another pattern](images/dp-state-machine/11-when-to-use-efcfb157.png)

*If a past choice limits the next one, add a state for it.*

### Classic Problems

- Best Time to Buy and Sell Stock II, LeetCode 122 (two states, the first example)
- Best Time to Buy and Sell Stock with Cooldown, LeetCode 309 (three states, the second example)
- Best Time to Buy and Sell Stock with Transaction Fee, LeetCode 714 (two states, a fee on each sale)
- Best Time to Buy and Sell Stock III and IV, LeetCode 123 and 188 (at most k transactions)
- House Robber, LeetCode 198 (robbed the last house or skipped it)

## 13. Key Takeaways

- A state is a short label for your situation at one step. State machine DP keeps the best value for every state at every step.
- Draw the states and arrows first. Each arrow is one choice with a cost or a gain.
- For each state today, take the max over every arrow that ends in it. That is the recurrence.
- Extra rules become extra states. A cooldown adds one state and a limit of k transactions adds a buy count to every state.
- Time is O(n × states). With `prev` and `curr` the space is O(states).
- Spot it when your next choice depends on what you did before, like holding a stock or resting after a sale.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Best Time to Buy and Sell Stock with Cooldown](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-cooldown/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/best-time-to-buy-and-sell-stock-with-cooldown.md) |
| 2 | [Best Time to Buy and Sell Stock III](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-iii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/best-time-to-buy-and-sell-stock-iii.md) |
