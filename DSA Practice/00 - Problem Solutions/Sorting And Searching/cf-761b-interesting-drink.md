# Interesting Drink

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: sorting, binary-search, arrays · Category: Sorting And Searching

> For each of several daily budgets, count how many shop prices are affordable, using a single sort followed by a binary search per query.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-761b-interesting-drink  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-761b-interesting-drink

## Problem Statement

Given the prices of n shops selling the same drink, and q separate daily budgets, determine for each day how many shops sell the drink at a price within that day's budget.

![For each day's budget, counting how many shop prices fall at or below it answers how many shops are affordable that day.](../images/cf-761b-interesting-drink/1786389996138-600627497.png)

*For each day's budget, counting how many shop prices fall at or below it answers how many shops are affordable that day.*

| Field | Detail |
|---|---|
| Problem Summary | For each of q daily budgets, count how many of n shop prices are affordable within that budget. |
| Input | The list of shop prices, followed by the list of daily budgets. |
| Output | For each day, the count of shops affordable within that day's budget. |
| Constraints | Both the number of shops and the number of days stay large enough that checking every shop for every day directly is far too slow. |
| Requirements | A shop is affordable on a given day exactly when its price does not exceed that day's budget. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort then binary search, recognizing that sorting the shop prices once allows every daily budget query to be answered by finding a single boundary position instead of scanning every shop again. |
| Difficulty | Beginner |
| Tags | Sorting, Binary Search, Arrays |
| Interview Focus | Recognizing that repeated counting queries against a fixed, unchanging collection are answered far more efficiently once that collection is sorted, turning each query into a single binary search. |

---

## Understand the Problem

Once the shop prices are sorted from smallest to largest, every shop affordable within a given budget forms a contiguous stretch starting from the very cheapest shop. Finding how many shops fall within this stretch for a given budget is exactly the same as finding the position where that budget would fit into the sorted list, a task that binary search performs directly.

> **A Simple Way to Picture This**
> 
> Picture lining up every shop from cheapest to most expensive, and for each day's budget, sliding a marker along that line to find exactly where affordable shops end and unaffordable ones begin.

---

## Understand with Examples

### Example: prices 1, 2, 3, budget 2

Sorting the prices gives 1, 2, 3. A budget of 2 affords the shops priced 1 and 2, but not the shop priced 3, giving a count of 2 affordable shops for that day.

![Sorting the prices to 1, 2, 3 and applying a budget of 2 covers exactly the first 2 shops in that sorted order.](../images/cf-761b-interesting-drink/1786389998139-997392368.png)

*Sorting the prices to 1, 2, 3 and applying a budget of 2 covers exactly the first 2 shops in that sorted order.*

### Example: prices 1, 2, 3, budget 4

With the same sorted prices 1, 2, 3, a budget of 4 exceeds every shop's price, affording all 3 shops for that day.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the set of shops affordable within any given budget always forms the cheapest shops, once the prices are sorted.  
>   
> Observation 2: counting how many shops fall within this cheapest stretch is the same as locating where the budget would be inserted into the sorted list.  
>   
> Observation 3: binary search finds this insertion point directly, without needing to check every shop individually.  
>   
> Observation 4: sorting the prices only needs to happen once, regardless of how many separate daily budgets are asked about afterward.  
>   
> Observation 5: this means every day's query can be answered independently and efficiently using the same sorted list.

![Sorting the prices once, ahead of every query, is what makes each individual day's answer fast to compute.](../images/cf-761b-interesting-drink/1786389999759-674133146.png)

*Sorting the prices once, ahead of every query, is what makes each individual day's answer fast to compute.*

This turns the problem into 1 sort, followed by 1 binary search per daily budget.

---

## Brute Force Solution

A brute force approach might, for every single day's budget, scan through every shop's price directly, counting how many of them fall within that day's budget.

### Step by step algorithm

- For each day's budget, start a running count at 0.
- Scan through every shop's price in the original list.
- Whenever a shop's price does not exceed the current day's budget, increase the running count.
- Report the running count as that day's answer.
- Repeat this entire scan independently for every day.

![Rescanning every shop's price for every single day repeats work that sorting once and searching would avoid entirely.](../images/cf-761b-interesting-drink/1786390001910-222038128.png)

*Rescanning every shop's price for every single day repeats work that sorting once and searching would avoid entirely.*

**python**

```python
def brute_force(prices, budgets):
    answers = []

    for budget in budgets:
        count = 0
        for price in prices:
            if price <= budget:
                count += 1
        answers.append(count)

    return answers
```

**java**

```java
static int[] bruteForce(int[] prices, int[] budgets) {
    // Rescan every shop's price directly for every single day's
    // budget, counting how many are affordable each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new int[budgets.length];
}
```

**cpp**

```cpp
vector<int> bruteForce(vector<int>& prices, vector<int>& budgets) {
    // Rescan every shop's price directly for every single day's
    // budget, counting how many are affordable each time.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return vector<int>(budgets.size());
}
```

### Why the code is written this way

- Every shop is checked directly against every day's budget, guaranteeing correctness by exhaustive comparison.
- A simple running count per day matches the problem's own requirement exactly.
- This approach works correctly, but rescanning every shop for every single day repeats an enormous amount of shared work.

---

## Analyze the Brute Force

Rescanning every shop's price for every single day means the total work grows with the number of shops multiplied by the number of days, which becomes impractical once both grow large, especially since the underlying list of shop prices never actually changes between days.

> **Time and Space Complexity**
> 
> Time: O(number of shops times number of days), from rescanning for every query.  
> Space: O(1) additional space beyond the running count.

This motivates sorting the shop prices once, then answering every day's query with a single binary search instead of a full rescan.

---

## Optimize the Solution

Sort every shop price once, ahead of any queries, then for each day's budget, binary search the sorted list for the position where that budget would fit, directly giving the count of affordable shops for that day.

![Sorting once and binary searching per query replaces rescanning every shop's price for every single day.](../images/cf-761b-interesting-drink/1786390003455-713688618.png)

*Sorting once and binary searching per query replaces rescanning every shop's price for every single day.*

- Sort every shop price from smallest to largest, once, before answering any queries.
- For each day's budget, binary search the sorted list for the last position whose price does not exceed that budget.
- The position found directly gives the count of shops affordable within that budget.
- Report this count as that day's answer.
- Repeat this single binary search independently for every remaining day.

---

## Optimized Solution

### Dry run for prices 3, 1, 2 and budget 2

Sorting the prices gives 1, 2, 3. Binary searching for where 2 fits finds that both 1 and 2 are affordable, while 3 is not, giving a count of 2 shops affordable for a budget of 2, directly from the sorted list without rescanning every price individually.

### Why This Works

Since sorting places every shop price in increasing order, the shops affordable within any given budget always form a single unbroken stretch starting from the cheapest shop, and binary search is exactly the right tool for finding where that stretch ends, since it exploits the sorted order to locate the boundary in a small number of comparisons rather than checking every shop 1 at a time.

### Code walkthrough

**python**

```python
import bisect

def solve(prices, budgets):
    prices = sorted(prices)
    return [bisect.bisect_right(prices, budget) for budget in budgets]
```

**java**

```java
static int[] solve(int[] prices, int[] budgets) {
    int[] sorted = prices.clone();
    Arrays.sort(sorted);

    int[] answers = new int[budgets.length];
    for (int i = 0; i < budgets.length; i++) {
        int lo = 0, hi = sorted.length;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (sorted[mid] <= budgets[i]) lo = mid + 1;
            else hi = mid;
        }
        answers[i] = lo;
    }
    return answers;
}
```

**cpp**

```cpp
vector<int> solve(vector<int> prices, vector<int>& budgets) {
    sort(prices.begin(), prices.end());

    vector<int> answers(budgets.size());
    for (int i = 0; i < (int)budgets.size(); i++) {
        answers[i] = upper_bound(prices.begin(), prices.end(), budgets[i]) - prices.begin();
    }
    return answers;
}
```

---

## Further Optimization (If Possible)

Since the sort happens only once regardless of the number of days, and each individual day's query is answered with a logarithmic binary search, this approach is already close to optimal, dominated only by the unavoidable cost of the initial sort.

> **Why There Is Only One Real Rule Here**
> 
> Every shop price must be examined at least once to sort them, and every query benefits from that sort afterward, so no further meaningful optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan for every day) | O(number of shops times number of days) | O(1) additional space | Correct but far too slow once both counts grow large. |
| Sort once, binary search per query | O((number of shops plus number of days) times its logarithm) | O(number of shops) for the sorted copy | The expected and correct approach, sharing 1 sort across every query. |

---

## Key Takeaways

The core idea is that sorting a fixed collection once, ahead of many repeated counting queries against it, turns each individual query into a fast binary search instead of a full rescan every time.

### Common Mistakes

- Rescanning the original unsorted list for every query instead of sorting once beforehand.
- Using a binary search variant that finds the wrong boundary, counting 1 too many or too few affordable shops.
- Forgetting that sorting must happen before any queries are answered, not interleaved with them.
- Mutating the original price list when a separate sorted copy might be needed elsewhere.

### Edge Cases

| Case | Detail |
|---|---|
| A budget smaller than every shop's price | Correctly results in 0 affordable shops for that day. |
| A budget larger than every shop's price | Correctly results in every shop being affordable that day. |
| A budget exactly matching some shop's price | Correctly includes that shop as affordable, since the requirement allows equal prices. |
| Every shop sharing the identical price | Correctly handled, since the sorted list still behaves consistently. |

### Interview Tips

This problem rewards recognizing that many independent queries against 1 fixed, unchanging collection almost always benefit from 1 shared preprocessing step, here sorting, done before answering any individual query. Clearly explaining why sorting turns a linear scan into a logarithmic search demonstrates a strong grasp of amortizing preprocessing cost across many queries.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if new shops could be added between queries, think about how a sorted structure supporting fast insertion, rather than a plain sorted array, would be needed instead.  
>   
> If they say what if you needed the actual cheapest affordable shops listed out, not just their count, think about how the same binary search position already identifies exactly which shops those are.  
>   
> If they say can you answer these queries without any extra space for a sorted copy, think about whether sorting the original list in place is acceptable given the problem's requirements.

### Interview Follow up Questions

- How would this approach change if new shops could be added dynamically between queries?
- How would you modify this approach to list out the actual affordable shops instead of just counting them?
- What would change if each shop also had a distinct daily fluctuating price instead of a fixed 1?
- How would you handle this problem if queries needed to run concurrently rather than 1 at a time?

### Pattern Connections

- Sort then binary search, a foundational pattern for efficiently answering many range or threshold based queries against a fixed collection.
- Amortizing preprocessing cost across many queries, a widely applicable technique whenever the same data is queried repeatedly.
- Using binary search to find an insertion boundary, a common building block across many counting and searching problems.

> **Complexity Summary**
> 
> The sort once, binary search per query approach runs in O((number of shops plus number of days) times its logarithm) time, using O(number of shops) space for the sorted list.

---

## Final Summary

- Pattern: sort then binary search for repeated threshold queries.
- Core Idea: sorting the shop prices once turns every daily budget query into a single binary search for a boundary position.
- Time: O((number of shops plus number of days) times its logarithm), from 1 sort and 1 search per query.
- Space: O(number of shops), for the sorted list.
- Most Important Observation: affordable shops always form a contiguous stretch from the cheapest shop once prices are sorted.
- Interview Difficulty: beginner, a clean introduction to sort then binary search.
- One line memory trick: sort once, then binary search each budget for its affordability boundary.

---

# Practice in the code editor

## Problem

Vasiliy likes to rest after hard work, so you may often meet him in some bar nearby. As all programmers do, he loves the famous drink Beecola, which can be bought in n different shops in the city. It is known that the price of one bottle in shop i is equal to x_i coins.

Vasiliy plans to buy his favorite drink for q consecutive days. He knows that on the i-th day he will be able to spend m_i coins. Now, for each of the days he wants to know in how many different shops he can buy a bottle of Beecola.

Notes:
- Vasiliy can buy a bottle in shop i on day j exactly when x_i <= m_j.
- Every day is independent: buying on one day does not change the prices or the money available on other days.
- Several shops can have the same price, and each of them is counted.
- On Codeforces the budgets are given one per line and the answers are printed one per line. In this version all q budgets are on a single line and all q answers are printed on a single line.

Input format:
The first line contains a single integer n, the number of shops. The second line contains n integers x_1, x_2, ..., x_n, the prices in the shops. The third line contains a single integer q, the number of days. The fourth line contains q integers m_1, m_2, ..., m_q separated by spaces, the number of coins Vasiliy can spend on each day.

Output format:
Print q integers on one line separated by spaces. The i-th integer is the number of shops where Vasiliy can buy a bottle on day i.

## Examples

**Example 1**

```
Input:  x = [3,1,2], m = [1,2,3,4]
Output: [1,2,3,3]
```

With 1 coin only the shop with price 1 is affordable. With 2 coins the shops with prices 1 and 2 are affordable. With 3 or 4 coins all three shops are affordable.
**Example 2**

```
Input:  x = [5], m = [1,10]
Output: [0,1]
```

On the first day 1 coin is not enough for the price 5. On the second day 10 coins are enough, so 1 shop is affordable.
**Example 3**

```
Input:  x = [2,2,2,2], m = [2]
Output: [4]
```

All four shops sell the bottle for 2 coins, which is exactly the budget, so all 4 are counted.

## Constraints

- `1 <= n <= 10^5`
- `1 <= x_i <= 10^5`
- `1 <= q <= 10^5`
- `1 <= m_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort the shop prices once, before answering any queries.

</details>

<details><summary>Hint 2</summary>

Affordable shops always form a contiguous stretch of the cheapest shops.

</details>

<details><summary>Hint 3</summary>

Binary search each budget against the sorted list to find that stretch's size directly.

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
    for (auto &v : prices) cin >> v;
    int q;
    cin >> q;
    vector<int> budgets(q);
    for (auto &v : budgets) cin >> v;

    // Write your solution here.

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
        int q = sc.nextInt();
        int[] budgets = new int[q];
        for (int i = 0; i < q; i++) budgets[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    prices = list(map(int, input().split()))
    q = int(input())
    budgets = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const prices = lines[1].split(' ').map(Number);
const q = parseInt(lines[2]);
const budgets = lines[3].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
3 1 2
4
1 2 3 4
```

Expected output:

```
1 2 3 3
```

