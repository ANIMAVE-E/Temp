# Best Time to Buy and Sell Stock

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: arrays, greedy · Category: Arrays

> Brute force to optimized: checking every buy and sell pair versus a single pass running minimum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/best-time-to-buy-and-sell-stock  
Code editor: https://algorithmxlr8.io/solve-dsa/best-time-to-buy-and-sell-stock

## 1. Problem Statement

**Problem Summary:** Given an array prices where prices[i] is the price of a stock on day i, choose a single day to buy and a later single day to sell to maximize profit. Return the maximum profit possible, or 0 if no profit can be made.

![](../images/best-time-to-buy-and-sell-stock/1784797384457-14978396.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given prices, choose one buy day and one later sell day to maximize sell price minus buy price, or return 0 if no profitable pair exists. |
| Input | prices, an array of integers, prices[i] is the price on day i. |
| Output | A single integer, the maximum achievable profit, or 0. |
| Constraints | 1 <= prices.length <= 100000, prices are non negative integers. |
| Requirements | This is a pure computation with a single numeric answer; the sell day must come strictly after the buy day, and exactly one buy and one sell are allowed, not multiple transactions. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Single pass tracking a running extremum, the lowest price seen so far, and comparing every new value against that one summary statistic instead of against every earlier value individually. |
| Difficulty | Beginner |
| Tags | Arrays, Greedy |
| Interview Focus | Recognizing that for a fixed sell day, only the single lowest price among all earlier days matters, not each earlier price individually, collapsing a pairwise comparison into a one pass running minimum. |

---

## 3. Understand the Problem

Given an array **prices** where prices[i] is the price of a stock on day i, choose a single day to buy and a later single day to sell to maximize profit. Return the maximum profit possible, or 0 if no profit can be made.

> **Analogy: Buying Low and Selling High, Once**
> 
> Like watching a stock ticker for a single trading opportunity: buy on the cheapest day seen so far and sell on the day that gives the best gain over that cheapest price, remembering that a sale can only happen after the purchase, never before it.

![](../images/best-time-to-buy-and-sell-stock/1784663859181-272380133.png)

*Buy on one day, sell on a later day, maximize the difference*

---

## 4. Understand with Examples

### Example: prices = [7, 1, 5, 3, 6, 4]

| Step | Result |
|---|---|
| Buy at price 1 (day index 1) | lowest price seen |
| Sell at price 6 (day index 4) | best later price |
| Answer | 6 minus 1 equals 5 |

### Example: prices = [7, 6, 4, 3, 1]

| Step | Result |
|---|---|
| Prices only ever decrease | no later day is ever higher than an earlier one |
| Answer | 0, no profit is possible |

### Edge case: prices = [5]

With only a single day of prices, there is no later day available to sell on, so the maximum profit is **0**.

---

## 5. How Should We Think?

It is worth asking, for any single fixed day chosen to sell on, exactly how much information about every earlier day actually needs to be kept.

> 💡 **How Should We Think?**
> 
> Observation 1: For a fixed sell day, the best possible profit only ever depends on the single lowest price among every earlier day, not on each of those earlier prices individually.  
>   
> Observation 2: That means the whole nested comparison can collapse into a single running summary statistic, the minimum price seen so far, carried forward through one pass, rather than a hash set or a running total.  
>   
> Observation 3: Testing prices equal to [7, 1, 5, 3, 6, 4] confirms it, the best profit at day index 4, price 6, only ever needs to know that the minimum price among days 0 through 3 was 1, not each of those four individual prices.  
>   
> Observation 4: On every day, computing today's possible profit against that one running minimum, and keeping the best profit seen, is enough to guarantee the true maximum is found by the end of the pass.

Recognizing that only a single running minimum needs to be carried forward, not the whole history of earlier prices, is what turns a pairwise comparison into a single linear pass.

---

## 6. Brute Force Solution

Check every possible pair of a buy day and a later sell day, computing the profit for each and keeping track of the best one seen.

### Step by step algorithm

- For every day i, consider every later day j.
- Compute the profit as prices[j] minus prices[i].
- Keep the largest profit seen across every pair, or 0 if every pair is negative.

**python**

```python
def max_profit(prices):
    best = 0
    n = len(prices)
    for i in range(n):                                      # every possible buy day
        for j in range(i + 1, n):                             # every possible later sell day
            profit = prices[j] - prices[i]
            best = max(best, profit)                              # keep the best profit seen so far
    return best


if __name__ == "__main__":
    prices = [7, 1, 5, 3, 6, 4]
    print(max_profit(prices))
```

**java**

```java
import java.util.*;

public class Main {
    int maxProfit(int[] prices) {
        int best = 0;
        int n = prices.length;
        for (int i = 0; i < n; i++) {                             // every possible buy day
            for (int j = i + 1; j < n; j++) {                       // every possible later sell day
                int profit = prices[j] - prices[i];
                best = Math.max(best, profit);                          // keep the best profit seen so far
            }
        }
        return best;
    }

    public static void main(String[] args) {
        int[] prices = {7, 1, 5, 3, 6, 4};
        Main solution = new Main();
        System.out.println(solution.maxProfit(prices));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProfit(vector<int>& prices) {
    int best = 0;
    int n = (int)prices.size();
    for (int i = 0; i < n; i++) {                              // every possible buy day
        for (int j = i + 1; j < n; j++) {                        // every possible later sell day
            int profit = prices[j] - prices[i];
            best = max(best, profit);                                // keep the best profit seen so far
        }
    }
    return best;
}

int main() {
    vector<int> prices = {7, 1, 5, 3, 6, 4};
    cout << maxProfit(prices) << endl;
    return 0;
}
```

### Why the code is written this way

- best starts at 0, matching the requirement that a profit of 0 is returned when no pair is genuinely profitable.
- The inner loop only considers days strictly after i, so a sell day is never allowed to come before or on the same day as the buy day.
- Every pair's profit is compared directly against the running best, with no early exit, since any later pair could still turn out to be the true maximum.

---

## 7. Analyze the Brute Force

Every valid buy and sell pair is considered, so the best possible profit is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for the nested loop over every pair of days.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** most of these pairs are irrelevant. For a fixed sell day, only the single lowest price seen on any earlier day actually matters, not every earlier price individually.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair works but is wasteful: for a given sell day, every earlier day gets compared individually, even though only the single cheapest one among them could ever produce the best profit.  
>   
> What actually needs to be remembered from everything seen so far: just one number, the lowest price encountered on any earlier day.  
>   
> Can that one running number replace the entire inner loop: yes, comparing today's price against the running minimum gives exactly the same best-case profit that scanning every earlier day individually would have found.  
>   
> Does this still correctly forbid selling before buying: yes, the running minimum is only ever updated using days already passed, so any profit computed against it always corresponds to a valid, later sell day.  
>   
> The core idea: walk the prices once, updating a running minimum price and comparing today's price against it to update the best profit seen.

Walk through the prices once, keeping track of the lowest price seen so far. On every day, compute the profit from selling today against that running minimum, and keep the best profit seen. This removes the need to re-examine every earlier day for each later day.

---

## 9. Optimized Solution

Track the minimum price seen so far and the best profit found so far in a single pass.

### Dry run for prices = [7, 1, 5, 3, 6, 4]

| Day price | Min price so far | Profit today | Best profit so far |
|---|---|---|---|
| 7 | 7 | 0 | 0 |
| 1 | 1 | 0 | 0 |
| 5 | 1 | 4 | 4 |
| 3 | 1 | 2 | 4 |
| 6 | 1 | 5 | 5 |
| 4 | 1 | 3 | 5 |

![](../images/best-time-to-buy-and-sell-stock/1784663860674-946207363.png)

*Optimized: one pass, tracking the running minimum price and the best profit so far*

**python**

```python
def max_profit(prices):
    min_price = float('inf')
    best = 0
    for price in prices:
        min_price = min(min_price, price)                       # cheapest day to buy seen so far
        best = max(best, price - min_price)                     # profit from selling today at this price
    return best


if __name__ == "__main__":
    prices = [7, 1, 5, 3, 6, 4]
    print(max_profit(prices))
```

**java**

```java
public class Main {
    int maxProfit(int[] prices) {
        int minPrice = Integer.MAX_VALUE;
        int best = 0;
        for (int price : prices) {
            minPrice = Math.min(minPrice, price);                     // cheapest day to buy seen so far
            best = Math.max(best, price - minPrice);                  // profit from selling today at this price
        }
        return best;
    }

    public static void main(String[] args) {
        int[] prices = {7, 1, 5, 3, 6, 4};
        Main solution = new Main();
        System.out.println(solution.maxProfit(prices));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProfit(vector<int>& prices) {
    int minPrice = INT_MAX;
    int best = 0;
    for (int price : prices) {
        minPrice = min(minPrice, price);                            // cheapest day to buy seen so far
        best = max(best, price - minPrice);                         // profit from selling today at this price
    }
    return best;
}

int main() {
    vector<int> prices = {7, 1, 5, 3, 6, 4};
    cout << maxProfit(prices) << endl;
    return 0;
}
```

### Why This Works

This works because the running minimum, at the moment any given day is reached, always equals the true lowest price among every strictly earlier day, exactly the one value that matters for computing the best possible profit if that day were chosen as the sell day; comparing today's price against that running minimum and updating the best-so-far therefore considers every valid buy-sell pair's best case, without ever comparing against an invalid, later buy day.

| Case | What Happens | Result |
|---|---|---|
| Today's price is lower than the running minimum | The running minimum is updated to today's price | A cheaper potential buy day is now available for future days to sell against |
| Today's price minus the running minimum exceeds the best profit so far | The best profit so far is updated | The best valid buy-sell pair found up to this point is captured |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per day.  
> **Space:** O(1), only two running values are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every buy-sell pair) | O(n squared) | O(1) | Not applicable, a single numeric answer with no ordering requirement | Correct, but wastes effort comparing against every earlier day instead of just the cheapest one. |
| Optimized (running minimum, single pass) | O(n) | O(1) | Not applicable, a single numeric answer with no ordering requirement | The standard answer, a genuine complexity class improvement with the same O(1) space. |

---

## 11. Key Takeaways

This is the simplest member of the "buy low, sell high" family of stock problems, and the running minimum pattern used here (track the best value seen so far, compare everything against it in one pass) reappears throughout array problems that ask for a best pair or best difference.

### Common Mistakes

- Using the brute force nested loop approach, which is correct but unnecessarily slow for large inputs.
- Allowing a sell day to come before or on the same day as the buy day, which the single pass approach naturally avoids since only prices seen so far are ever used as the minimum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single price, or an empty array | Both should return 0. |
| Strictly decreasing prices | No profitable pair exists and the answer stays 0. |

### Interview Tips

Mention explicitly that this variant only allows a single buy and a single sell, since a very similar looking problem allows unlimited transactions and needs a different approach entirely.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every pair"**, think: track the running minimum price seen so far, compare every day against just that one value.  
> If the interviewer says **"what if multiple transactions were allowed"**, think: that is a different problem, requiring a different, more general approach.  
> If the interviewer says **"how do you guarantee the sell day comes after the buy day"**, think: the running minimum only ever reflects days already passed, so any profit computed against it is automatically valid.

### Interview Follow-up Questions

- Why does only the single lowest earlier price matter, rather than every earlier price individually?
- How would this change if unlimited buy and sell transactions were allowed, as in "Best Time to Buy and Sell Stock II"?
- How would you solve the variant with at most two transactions, "Best Time to Buy and Sell Stock III"?
- How would you adapt this approach if a transaction fee were charged on every sale?
- How would you modify this to also return which two days achieve the maximum profit, not just the profit itself?

### Pattern Connections

- Kadane's Algorithm for Maximum Subarray, which reuses this exact single pass, running-best-so-far shape to track a running sum instead of a running minimum price.
- Missing Number's sum and XOR tricks, which similarly replace tracking many individual values with one or two running summary numbers.
- Best Time to Buy and Sell Stock II and III, which extend this same greedy, single pass family to allow more transactions.
- Any "best pair" or "best difference" problem, where tracking a single running extremum in one pass usually replaces an O(n squared) pairwise comparison.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** single pass tracking a running extremum, the lowest price seen so far, and comparing every new value against that one summary statistic instead of against every earlier value individually.
- **Core Idea:** for a fixed sell day, only the single lowest price among all earlier days matters, so tracking a running minimum and comparing today's price against it, in one pass, finds the same answer a full pairwise comparison would.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(1) for both versions.
- **Most Important Observation:** a pairwise comparison problem can often collapse into a single running extremum when only the best earlier value, not every earlier value, actually matters.
- **Interview Difficulty:** easy to write the brute force; recognizing that a single running minimum replaces the entire inner loop is what shows real understanding.
- **One line memory trick:** track the running minimum price, compare today against it, keep the best profit seen.

---

# Practice in the code editor

## Problem

You are given an array prices where prices[i] is the price of a given stock on the ith day.

You want to maximize your profit by choosing a single day to buy one stock and choosing a different day in the future to sell that stock.

Return the maximum profit you can achieve from this transaction. If you cannot achieve any profit, return 0.

You must buy before you sell, so the selling day has to come strictly after the buying day. You make at most one transaction: either you buy once and sell once, or you do nothing and earn 0. Buying on day i and selling on day j earns prices[j] - prices[i].

Input format: the first line contains an integer n, the number of days. The second line contains n space separated integers, the prices in day order.

Output format: print a single integer, the maximum profit.

## Examples

**Example 1**

```
Input:  prices = [7,1,5,3,6,4]
Output: 5
```

Buy on day 2 (price = 1) and sell on day 5 (price = 6), profit = 6 - 1 = 5. Note that buying on day 2 and selling on day 1 is not allowed because you must buy before you sell.
**Example 2**

```
Input:  prices = [7,6,4,3,1]
Output: 0
```

In this case, no transactions are done and the max profit = 0.
**Example 3**

```
Input:  prices = [2,4,1,7]
Output: 6
```

Buy on day 3 (price = 1) and sell on day 4 (price = 7), profit = 6. This beats buying at 2 and selling at 4 or at 7, because the lowest price comes later.

## Constraints

- `1 <= prices.length <= 10^5`
- `0 <= prices[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

For any day you might sell, the best possible buy day is whichever earlier day had the lowest price so far.

</details>

<details><summary>Hint 2</summary>

Scan the prices once, keeping a running minimum price seen so far.

</details>

<details><summary>Hint 3</summary>

At each day, compute what the profit would be if you sold today after buying at that running minimum, and keep track of the best such profit seen across the whole scan.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> prices(n);
    for (int i = 0; i < n; i++) cin >> prices[i];

    // Write your solution here.
    // Print the maximum profit achievable from a single buy followed by a
    // single later sell, or 0 if no profit is possible.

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
        long[] prices = new long[n];
        for (int i = 0; i < n; i++) prices[i] = sc.nextLong();

        // Write your solution here.
        // Print the maximum profit achievable from a single buy followed by a
        // single later sell, or 0 if no profit is possible.
    }
}

```

**python**

```python
def main():
    n = int(input())
    prices = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum profit achievable from a single buy followed by a
    # single later sell, or 0 if no profit is possible.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const prices = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum profit achievable from a single buy followed by a
// single later sell, or 0 if no profit is possible.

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
5
```
**Test 2**

Input:

```
5
7 6 4 3 1
```

Expected output:

```
0
```

