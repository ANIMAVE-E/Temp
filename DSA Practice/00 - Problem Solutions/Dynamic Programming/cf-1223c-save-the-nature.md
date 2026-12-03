# Save the Nature

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: binary-search, greedy, dynamic-programming · Category: Dynamic Programming

> Find the minimum number of tickets to sell, in the best order, to reach a required total contribution, using binary search over the ticket count combined with a greedy percentage based assignment.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1223c-save-the-nature  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1223c-save-the-nature

## Problem Statement

There are n tickets to sell in any chosen order. Every a-th sold ticket contributes x percent of its price to one program, every b-th sold ticket contributes y percent of its price to another program, and a ticket that qualifies for both contributes the combined x plus y percent. Find the minimum number of tickets that must be sold, using the best possible order, to reach a total contribution of at least k, or report that it is impossible even after selling every ticket.

![Arranging the highest priced tickets into the positions with the highest combined contribution percentage always maximizes the total contribution for any fixed number of tickets sold.](../images/cf-1223c-save-the-nature/1786309299730-411811101.png)

*Arranging the highest priced tickets into the positions with the highest combined contribution percentage always maximizes the total contribution for any fixed number of tickets sold.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of tickets to sell, in the best possible order, to reach a total contribution of at least k. |
| Input | The ticket prices, the first program's percentage and interval, the second program's percentage and interval, and the required total contribution. |
| Output | The minimum number of tickets needed, or negative 1 if even selling all tickets cannot reach the requirement. |
| Constraints | Up to 200000 tickets per query, with prices as multiples of 100 and a required contribution up to 100000000000000. |
| Requirements | A ticket at a position divisible by both intervals contributes the combined percentage of both individual programs. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search over the number of tickets sold, combined with a greedy assignment of the highest priced tickets to the positions carrying the highest contribution percentage. |
| Difficulty | Advanced |
| Tags | Binary Search, Greedy, Dynamic Programming |
| Interview Focus | Recognizing that the maximum achievable contribution for a fixed number of tickets sold only ever increases as more tickets are sold, making binary search valid, and that within any fixed number of tickets, greedily assigning the priciest tickets to the highest percentage positions always maximizes the total. |

---

## Understand the Problem

For any fixed number of tickets sold, the positions naturally split into 4 categories based on whether they are divisible by the first interval, the second interval, both, or neither, and each category carries its own fixed contribution percentage. Since the maximum achievable contribution for a fixed ticket count only ever increases as more tickets are allowed to be sold, binary searching over the number of tickets sold correctly finds the smallest count that reaches the required total. Within any fixed ticket count, since only the position category matters for the contribution rate, sorting the ticket prices in decreasing order and assigning the priciest tickets to whichever category carries the highest percentage always produces the maximum possible total contribution for that specific ticket count.

> **A Simple Way to Picture This**
> 
> Picture assigning valuable prizes to different tiers of a raffle, where some tiers pay out a much higher percentage bonus than others. Always placing the single most valuable prize into the highest paying tier, then the next most valuable prize into whichever tier pays the next highest, always maximizes the total bonus paid out for any fixed number of prizes distributed.

---

## Understand with Examples

### Example: a single ticket priced 100, with a 50 percent program every 1st ticket and a 49 percent program every 1st ticket

Since this single ticket qualifies for both programs simultaneously, its total contribution is 50 plus 49 percent of its price, which is 99 percent of 100, giving exactly 99. Since even selling the only available ticket falls short of the required 100, no arrangement can ever reach the target, correctly giving an answer of negative 1.

![Even after selling every available ticket, if the maximum possible total contribution still falls short of the target, the answer is always negative 1.](../images/cf-1223c-save-the-nature/1786309301969-761563984.png)

*Even after selling every available ticket, if the maximum possible total contribution still falls short of the target, the answer is always negative 1.*

### Example: 3 tickets each priced 1000000000, with 2 programs each taking 50 percent every 1st ticket

Since every single ticket sold qualifies for both programs simultaneously, each one contributes the full combined 100 percent of its price, meaning even just 1 ticket sold already contributes 1000000000, and 2 tickets sold contributes 2000000000. Selling all 3 tickets reaches a total contribution of exactly 3000000000, meeting the required target precisely, giving an answer of exactly 3, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the maximum achievable contribution for a fixed number of tickets sold never decreases as more tickets are allowed to be sold, making binary search a valid technique for finding the minimum ticket count.  
>   
> Observation 2: for any fixed ticket count, every position falls into exactly 1 of 4 categories, contributing 0 percent, the first program's percentage, the second program's percentage, or the combined percentage.  
>   
> Observation 3: within a fixed ticket count, sorting the ticket prices in decreasing order and assigning them greedily to whichever category carries the highest remaining percentage always maximizes the total achievable contribution.  
>   
> Observation 4: combining binary search over the ticket count with this greedy maximum contribution calculation for each candidate count efficiently finds the true minimum number of tickets needed.

![Binary searching over the ticket count, combined with a greedy percentage based assignment for each candidate count, efficiently finds the minimum tickets needed.](../images/cf-1223c-save-the-nature/1786309303603-167075393.png)

*Binary searching over the ticket count, combined with a greedy percentage based assignment for each candidate count, efficiently finds the minimum tickets needed.*

This turns the whole problem into a binary search over the number of tickets sold, checking feasibility at each candidate count using a greedy, percentage based maximum contribution calculation.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible number of tickets sold, starting from 1 and increasing 1 at a time, computing the maximum achievable contribution from scratch for every single candidate count until the requirement is finally met.

### Step by step algorithm

- Starting with 1 ticket sold, compute the maximum achievable contribution using the greedy percentage based assignment for that specific count.
- If this maximum contribution meets the required target, report this specific ticket count as the answer.
- Otherwise, increase the number of tickets sold by 1 and repeat the same maximum contribution calculation for the new count.
- Continue this process until either the target is met or every available ticket has been sold without reaching it, in which case report negative 1.

![Trying every possible ticket count 1 at a time works correctly but repeats a large amount of overlapping computation compared to binary search.](../images/cf-1223c-save-the-nature/1786309305118-558604070.png)

*Trying every possible ticket count 1 at a time works correctly but repeats a large amount of overlapping computation compared to binary search.*

**python**

```python
from math import gcd

def brute_force(n, prices, x, a, y, b, k):
    sorted_prices = sorted(prices, reverse=True)
    l = a * b // gcd(a, b)

    def max_contribution(m):
        cnt_both = m // l
        cnt_a = m // a - cnt_both
        cnt_b = m // b - cnt_both
        rates = sorted([(x + y, cnt_both), (x, cnt_a), (y, cnt_b)], reverse=True)
        total = 0
        idx = 0
        for rate, cnt in rates:
            for i in range(idx, idx + cnt):
                total += sorted_prices[i] * rate
            idx += cnt
        return total

    target = k * 100
    for m in range(1, n + 1):
        if max_contribution(m) >= target:
            return m
    return -1
```

**java**

```java
static long bruteForce(int n, long[] prices, int x, int a, int y, int b, long k) {
    // Try every possible ticket count 1 at a time, recomputing the
    // maximum achievable contribution from scratch each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return -1;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<long long>& prices, int x, int a, int y, int b, long long k) {
    // Try every possible ticket count 1 at a time, recomputing the
    // maximum achievable contribution from scratch each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return -1;
}
```

### Why the code is written this way

- Every possible ticket count is tried 1 at a time, starting from the smallest possible value.
- For each candidate count, the maximum achievable contribution is recomputed directly using the greedy percentage based assignment.
- The first ticket count found to meet the required target is immediately returned as the answer.

---

## Analyze the Brute Force

This method is correct but slower than necessary, since trying every possible ticket count 1 at a time, each requiring its own recomputation, costs time proportional to the total number of tickets multiplied by the cost of each individual contribution calculation, which becomes noticeably slower than using binary search, especially across many independent queries.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, checking every possible ticket count individually.  
> Space: O(n) for storing the sorted prices and prefix sums.

The repeated linear scanning through every possible ticket count is the clear inefficiency, and recognizing that feasibility is monotonic in the ticket count allows binary search to replace this linear scan with a much faster logarithmic search instead.

---

## Optimize the Solution

Sort the ticket prices in decreasing order and precompute prefix sums, then binary search over the number of tickets sold, using the greedy percentage based maximum contribution calculation to check feasibility at each candidate count.

- Sort every ticket price in decreasing order and compute prefix sums for efficient range total queries.
- For a candidate ticket count, compute how many positions fall into each of the 4 contribution categories using the least common multiple of the 2 given intervals.
- Assign the highest priced tickets to the highest percentage category first, using the prefix sums to quickly compute each category's total contribution.
- Binary search over the ticket count, using this feasibility check to find the smallest count whose maximum achievable contribution meets the required target.

---

## Optimized Solution

### Dry run for 8 tickets with prices 100, 200, 100, 200, 100, 200, 100, 100

Sorting these prices in decreasing order and checking a candidate count of 6, the positions split into categories based on the given intervals, and assigning the highest priced tickets to the highest percentage categories first produces a maximum achievable contribution that meets the required target of 107, giving a final answer of exactly 6, matching the expected output.

### Why This Works

Since the maximum achievable contribution for a fixed ticket count never decreases as more tickets are allowed to be sold, binary searching over this count correctly finds the true minimum feasible value. Within any single fixed ticket count, since only which category a position falls into determines its contribution rate, sorting prices in decreasing order and greedily filling the highest percentage categories first always produces the maximum possible total for that count, since swapping any 2 assignments to increase a lower priced ticket's rate at the expense of a higher priced ticket's rate could never improve the total.

![Sorting prices in decreasing order and greedily filling the highest percentage categories first always maximizes the total achievable contribution for any fixed ticket count.](../images/cf-1223c-save-the-nature/1786309306675-444235936.png)

*Sorting prices in decreasing order and greedily filling the highest percentage categories first always maximizes the total achievable contribution for any fixed ticket count.*

### Code walkthrough

**python**

```python
from math import gcd

def solve(n, prices, x, a, y, b, k):
    sorted_prices = sorted(prices, reverse=True)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + sorted_prices[i]

    l = a * b // gcd(a, b)

    def max_contribution(m):
        cnt_both = m // l
        cnt_a = m // a - cnt_both
        cnt_b = m // b - cnt_both
        rates = sorted([(x + y, cnt_both), (x, cnt_a), (y, cnt_b)], reverse=True)
        total, idx = 0, 0
        for rate, cnt in rates:
            total += (prefix[idx + cnt] - prefix[idx]) * rate
            idx += cnt
        return total

    target = k * 100
    lo, hi, ans = 1, n, -1
    while lo <= hi:
        mid = (lo + hi) // 2
        if max_contribution(mid) >= target:
            ans = mid
            hi = mid - 1
        else:
            lo = mid + 1
    return ans
```

**java**

```java
static long solve(int n, long[] prices, int x, int a, int y, int b, long k) {
    // Sort prices, precompute prefix sums, then binary search over
    // the ticket count using the greedy category based check.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

**cpp**

```cpp
long long solve(int n, vector<long long>& prices, int x, int a, int y, int b, long long k) {
    // Sort prices, precompute prefix sums, then binary search over
    // the ticket count using the greedy category based check.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

---

## Further Optimization (If Possible)

Since sorting the prices and computing prefix sums costs O(n log n), and each binary search step only requires a constant number of prefix sum lookups, the entire binary search costs O(log n) additional steps, giving an overall running time of O(n log n) per query, comfortably efficient enough to handle this problem's largest allowed constraints across every independent query.

> **Why There Is Only One Real Rule Here**
> 
> Once the prices are correctly sorted and prefix summed, and the greedy category based assignment is correctly computed for any candidate ticket count, binary searching over this feasibility check is already the simplest possible way to find the true minimum ticket count.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ticket count individually) | O(n squared) | O(n) | Correct but slower than necessary, especially across many queries. |
| Optimized (binary search with a greedy feasibility check) | O(n log n) | O(n) | The expected answer, cleanly combining binary search with greedy percentage based assignment. |

---

## Key Takeaways

The core idea is that the maximum achievable contribution for a fixed ticket count is monotonic, enabling binary search, and that within any fixed count, greedily assigning the priciest tickets to the highest percentage categories always maximizes the achievable total.

### Common Mistakes

- Forgetting to use integer arithmetic carefully when comparing percentages against the target, risking floating point precision errors given the large possible values involved.
- Miscomputing the count of positions divisible by both intervals, forgetting to use the least common multiple rather than simply multiplying the 2 intervals together.
- Not sorting the prices in decreasing order before applying the greedy category based assignment, leading to a suboptimal contribution calculation.
- Forgetting to check the fully sold case separately, potentially missing a genuinely impossible configuration that should report negative 1.

### Edge Cases

| Case | Detail |
|---|---|
| The required contribution is unreachable even after selling every single ticket | Correctly detected and reported as negative 1. |
| Every ticket qualifies for both programs simultaneously | Every position contributes the full combined percentage, often reaching the target with very few tickets sold. |
| The 2 given intervals share no common factor beyond 1 | The least common multiple becomes their direct product, correctly used for counting the combined category. |
| A required contribution that is met exactly by selling every single available ticket | Correctly identified as the minimum feasible count, equal to the total number of tickets. |

### Interview Tips

This problem rewards recognizing the 2 separate but complementary techniques needed together, binary search for the monotonic ticket count feasibility, and greedy percentage based assignment for maximizing contribution within any fixed count. Clearly explaining why sorting prices in decreasing order and filling the highest percentage categories first is always optimal demonstrates solid greedy exchange argument reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 or more separate programs instead of just 2, think about how the number of distinct position categories would grow, requiring a more general combinatorial counting approach for each candidate ticket count.  
>   
> If they say can you also report the actual optimal ticket order, not just the minimum count, think about directly constructing the arrangement from the greedy category assignment used during the feasibility check.  
>   
> If they say what if ticket prices could change between queries, think about how the sorting and prefix sum precomputation would need to be redone for each updated query.

### Interview Follow up Questions

- How would this problem change if there were 3 or more separate contribution programs instead of just 2?
- Can you also reconstruct the actual optimal ticket selling order, not just the minimum count needed?
- What if ticket prices could be updated between queries, how would you maintain an efficient solution?
- How would you formally prove that the greedy decreasing price assignment to decreasing percentage categories is always optimal?

### Pattern Connections

- Binary search on the answer, a common technique whenever feasibility is monotonic in some quantity being searched over.
- Greedy exchange argument problems, where sorting and matching by rank always produces the optimal pairing between 2 sequences.
- Combining binary search with a greedy feasibility check, a recurring powerful pattern across many optimization problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time per query, dominated by sorting and the binary search, using O(n) space for the sorted prices and prefix sums.

---

## Final Summary

- Pattern: binary search over the number of tickets sold, combined with a greedy percentage based feasibility check.
- Core Idea: the maximum achievable contribution for a fixed ticket count is monotonic, and greedy price to percentage assignment maximizes it for any fixed count.
- Time: O(n log n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: sorting prices in decreasing order and filling the highest percentage categories first always maximizes the achievable total.
- Interview Difficulty: advanced, requiring the combination of binary search with a careful greedy assignment argument.
- One line memory trick: binary search the ticket count, greedily assign sorted prices to sorted percentage categories to check feasibility.

---

# Practice in the code editor

## Problem

You are a cashier in a cinema and you have n tickets to sell. The price of the i-th ticket is p_i. You may choose the order in which the tickets are sold (any permutation of the tickets).

The cinema takes part in two ecological programs applied to the order you choose:
- x% of the price of every a-th sold ticket (the a-th, 2a-th, 3a-th and so on) goes to renewable energy research.
- y% of the price of every b-th sold ticket (the b-th, 2b-th, 3b-th and so on) goes to pollution abatement.

If a ticket falls into both programs, (x + y)% of its price is contributed. All prices are multiples of 100, so no rounding is needed. For example, with prices [400, 100, 300, 200], 10% of every 2nd ticket and 20% of every 3rd ticket, the order [100, 200, 300, 400] contributes 100 * 0 + 200 * 0.1 + 300 * 0.2 + 400 * 0.1 = 120, while [100, 300, 400, 200] contributes 130.

You want the total contribution to reach at least k after selling as few tickets as possible. Find the minimum number of tickets that must be sold (in the best order) to reach at least k, or report -1 if even selling all n tickets is not enough. You have to answer q independent queries.

Input format: The first line contains an integer q. Each query consists of five lines: the first contains n; the second contains n integers p_1, ..., p_n; the third contains x and a; the fourth contains y and b; the fifth contains k.

Output format: For each query print one integer on its own line, the minimum number of tickets, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  q = 1, n = 1, p = [100], x = 50, a = 1, y = 49, b = 1, k = 100
Output: -1
```

There is only one ticket, and both programs apply to it, so it contributes 99% of 100 = 99, which is less than 100.
**Example 2**

```
Input:  q = 1, n = 3, p = [1000000000,1000000000,1000000000], x = 50, a = 1, y = 50, b = 1, k = 3000000000
Output: 3
```

Every ticket is in both programs and contributes 100% of its price, 10^9. Reaching 3 * 10^9 needs all 3 tickets.

## Constraints

- `1 <= q <= 100`
- `1 <= n <= 2 * 10^5`
- `100 <= p_i <= 10^9 and p_i is a multiple of 100`
- `1 <= x, y <= 100 and x + y <= 100`
- `1 <= a, b <= n`
- `1 <= k <= 10^14`
- `The sum of n over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Feasibility is monotonic in the number of tickets sold, so binary search works.

</details>

<details><summary>Hint 2</summary>

For a fixed count, positions split into 4 categories by divisibility (using lcm for both).

</details>

<details><summary>Hint 3</summary>

Sort prices descending and assign to the highest percentage category first to maximize the total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    while (q--) {
        int n;
        cin >> n;
        vector<long long> p(n);
        for (auto &x : p) cin >> x;
        long long x, a, y, b, k;
        cin >> x >> a >> y >> b >> k;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            long[] p = new long[n];
            for (int i = 0; i < n; i++) p[i] = sc.nextLong();
            long x = sc.nextLong(), a = sc.nextLong(), y = sc.nextLong(), b = sc.nextLong(), k = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        p = list(map(int, input().split()))
        x, a = map(int, input().split())
        y, b = map(int, input().split())
        k = int(input())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const p = lines[idx++].split(' ').map(Number);
  const [x, a] = lines[idx++].split(' ').map(Number);
  const [y, b] = lines[idx++].split(' ').map(Number);
  const k = parseInt(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
1
100
50 1
49 1
100
```

Expected output:

```
-1
```
**Test 2**

Input:

```
1
3
1000000000 1000000000 1000000000
50 1
50 1
3000000000
```

Expected output:

```
3
```

