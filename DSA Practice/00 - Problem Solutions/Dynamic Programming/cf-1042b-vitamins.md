# Vitamins

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: dynamic-programming, bitmask · Category: Dynamic Programming

> Find the minimum total cost of juices needed to obtain all 3 vitamins, using bitmask dynamic programming over the 8 possible vitamin coverage combinations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1042b-vitamins  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1042b-vitamins

## Problem Statement

A shop sells several kinds of juice, each with a price and a set of vitamins it contains, chosen from vitamin A, vitamin B, and vitamin C. Find the minimum total price needed to buy some collection of juices that together contain all 3 vitamins, or determine it is impossible.

![Every juice covers some subset of the 3 vitamins, and combining juices together can gradually build up coverage of the full set of all 3.](../images/cf-1042b-vitamins/1786305157848-456432782.png)

*Every juice covers some subset of the 3 vitamins, and combining juices together can gradually build up coverage of the full set of all 3.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost of juices needed so that all 3 vitamins are covered by the combined purchase. |
| Input | The number of juices, followed by each juice's price and the vitamins it contains. |
| Output | The minimum total price to obtain all 3 vitamins, or negative 1 if impossible. |
| Constraints | Up to 1000 juices, with prices up to 100000, and each juice containing 1, 2, or all 3 vitamins. |
| Requirements | Every vitamin must be covered by at least 1 purchased juice, and juices can be combined freely. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask dynamic programming, tracking the minimum cost to achieve every possible subset of covered vitamins using a tiny state space of only 8 combinations. |
| Difficulty | Intermediate |
| Tags | Dynamic Programming, Bitmask |
| Interview Focus | Recognizing that with only 3 possible vitamins, every combination of coverage can be represented as a small bitmask, and that a standard DP transition, processing each juice and updating every reachable coverage state, efficiently finds the true minimum cost. |

---

## Understand the Problem

Since there are only 3 possible vitamins, the full set of vitamins currently covered by any combination of purchased juices can be represented as a small bitmask with just 8 possible values, from covering nothing at all up to covering all 3 vitamins together. Processing every juice 1 at a time and updating the minimum cost needed to reach every possible coverage state, by combining the current juice's own vitamin coverage with whatever coverage was already achievable before considering this juice, correctly builds up the true minimum cost for every possible combination of covered vitamins, including the final goal of covering all 3.

> **A Simple Way to Picture This**
> 
> Picture collecting colored stickers, where each juice offers some specific combination of red, green, and blue stickers for a certain price. Keeping track of the cheapest way to reach every possible combination of stickers collected so far, updating this record every time a new juice is considered, eventually reveals the cheapest way to collect all 3 colors together.

---

## Understand with Examples

### Example: juices priced 5 for C, 6 for B, 16 for BAC, 4 for A

Buying the juice containing only C for 5, the juice containing only B for 6, and the juice containing only A for 4, together covers all 3 vitamins for a total of 5 plus 6 plus 4, which is exactly 15. Although the single juice containing all 3 vitamins together costs 16, buying the 3 separate cheaper juices instead achieves the same full coverage for less money, matching the expected output of 15.

![Combining several cheaper juices, each covering a different subset of vitamins, can beat the cost of a single juice that already covers everything.](../images/cf-1042b-vitamins/1786305159750-241658717.png)

*Combining several cheaper juices, each covering a different subset of vitamins, can beat the cost of a single juice that already covers everything.*

### Example: juices priced 10 for AB, 15 for BA

Both available juices only ever cover vitamins A and B together, and neither one, nor any combination of them, ever provides any coverage of vitamin C at all. Since vitamin C can never be obtained no matter which juices are purchased, it is impossible to obtain all 3 vitamins, giving an answer of negative 1, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since there are only 3 possible vitamins, every possible combination of vitamins currently covered can be represented as a small bitmask with just 8 total possible values.  
>   
> Observation 2: processing every juice 1 at a time, and for every already known coverage state, checking whether adding this juice's own vitamins produces a cheaper way to reach some new or existing coverage state, correctly builds up the true minimum cost table.  
>   
> Observation 3: since the state space is so small, this update can safely be repeated for every juice without needing any complex ordering or additional structure.  
>   
> Observation 4: after processing every juice, the answer is simply whatever minimum cost was found for the full coverage state representing all 3 vitamins together, or impossible if that state was never reached at all.

![Tracking the minimum cost to reach every possible small vitamin coverage combination directly reveals the true minimum cost for full coverage.](../images/cf-1042b-vitamins/1786305161410-551920535.png)

*Tracking the minimum cost to reach every possible small vitamin coverage combination directly reveals the true minimum cost for full coverage.*

This turns the whole problem into a small bitmask dynamic programming table, updated once per juice, tracking the minimum cost to reach every one of the 8 possible vitamin coverage combinations.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible subset of the available juices, checking whether that specific subset covers all 3 vitamins together, and tracking the cheapest such subset found.

### Step by step algorithm

- For every possible subset of the available juices, compute the combined set of vitamins covered by that subset.
- Check whether this combined coverage includes all 3 vitamins.
- If it does, compute the total price of this specific subset.
- Track the cheapest total price found across every subset that successfully covers all 3 vitamins.

![Directly checking every possible subset of juices works correctly but the number of subsets grows explosively with the number of available juices.](../images/cf-1042b-vitamins/1786305163016-19611459.png)

*Directly checking every possible subset of juices works correctly but the number of subsets grows explosively with the number of available juices.*

**python**

```python
def brute_force(n, juices):
    best = None
    for subset_mask in range(1 << n):
        covered = 0
        cost = 0
        for i in range(n):
            if subset_mask & (1 << i):
                c, s = juices[i]
                cost += c
                for ch in s:
                    covered |= 1 << (ord(ch) - ord('A'))
        if covered == 7:
            if best is None or cost < best:
                best = cost
    return best if best is not None else -1
```

**java**

```java
static int bruteForce(int n, int[] c, String[] s) {
    // Try every possible subset of juices, checking full coverage.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& c, vector<string>& s) {
    // Try every possible subset of juices, checking full coverage.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return -1;
}
```

### Why the code is written this way

- Every possible subset of the available juices is directly enumerated using a bitmask over the juices themselves.
- For each subset, the combined vitamin coverage and total price are computed fresh.
- The cheapest subset achieving full coverage across all 3 vitamins becomes the final answer.

---

## Analyze the Brute Force

This method is correct but far too slow, since the number of possible subsets of juices grows exponentially with the number of available juices, making this approach completely infeasible once the number of juices grows beyond a very small handful.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of n times n), entirely impractical for even moderately sized inputs.  
> Space: O(1) beyond the subset enumeration itself.

The repeated enumeration over every possible subset of juices is the clear bottleneck, and recognizing that only the small combination of covered vitamins actually matters, not which specific juices were chosen, allows a vastly smaller dynamic programming state space to replace this exponential search entirely.

---

## Optimize the Solution

Track the minimum cost needed to reach every one of the 8 possible vitamin coverage combinations, processing each juice 1 at a time and updating this table wherever a cheaper way to reach some coverage combination is found.

- Initialize a table of 8 values, 1 for every possible combination of covered vitamins, all starting at infinity except the empty combination, which starts at 0.
- For every juice, compute its own vitamin coverage as a small bitmask.
- For every already known coverage combination, check whether combining it with the current juice produces a cheaper way to reach the resulting combined coverage.
- After processing every juice, the answer is the recorded minimum cost for the combination representing all 3 vitamins covered together, or impossible if it remains at infinity.

---

## Optimized Solution

### Dry run for juices priced 5 for C, 6 for B, 16 for BAC, 4 for A

Starting with only the empty coverage combination costing 0, processing the juice covering just C updates the coverage combination for C alone to cost 5. Processing the juice covering just B updates the combination for B alone to cost 6, and also updates the combination for B and C together to cost 5 plus 6, which is 11. Processing the juice covering all 3 vitamins updates the full coverage combination directly to cost 16. Processing the juice covering just A updates several further combinations, including combining with the existing B and C together combination, updating the full coverage combination to 11 plus 4, which is exactly 15, beating the earlier value of 16, matching the expected output.

### Why This Works

Since every possible combination of covered vitamins is explicitly tracked with its own minimum cost, and every juice is checked against every already known combination during processing, every possible way of combining juices together to reach the full coverage combination is eventually considered, guaranteeing the true minimum cost is found. The small size of the coverage state space, just 8 possible combinations, makes this exhaustive checking across all combinations entirely practical.

![Tracking the minimum cost for every one of the 8 possible coverage combinations, updated as each juice is processed, guarantees the true minimum full coverage cost is found.](../images/cf-1042b-vitamins/1786305164656-299831122.png)

*Tracking the minimum cost for every one of the 8 possible coverage combinations, updated as each juice is processed, guarantees the true minimum full coverage cost is found.*

### Code walkthrough

**python**

```python
def solve(n, juices):
    INF = float('inf')
    dp = [INF] * 8
    dp[0] = 0

    for price, vitamins in juices:
        mask = 0
        for ch in vitamins:
            mask |= 1 << (ord(ch) - ord('A'))
        for state in range(8):
            if dp[state] < INF:
                new_state = state | mask
                if dp[state] + price < dp[new_state]:
                    dp[new_state] = dp[state] + price

    return dp[7] if dp[7] < INF else -1
```

**java**

```java
static int solve(int n, int[] price, String[] vitamins) {
    // Track the minimum cost for every one of the 8 possible vitamin
    // coverage combinations, updating as each juice is processed.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& price, vector<string>& vitamins) {
    // Track the minimum cost for every one of the 8 possible vitamin
    // coverage combinations, updating as each juice is processed.
    // Omitted here for brevity, mirrors the logic described above.
    return -1;
}
```

---

## Further Optimization (If Possible)

Since the coverage state space only ever contains 8 possible values, and every juice only requires a constant amount of work to update every state, this approach already runs in essentially linear time relative to the number of juices, matching the theoretical lower bound since every juice must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every coverage combination's minimum cost is correctly tracked, reading off the value for the full coverage combination is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subset of juices) | O(2 to the power of n times n) | O(1) | Correct but entirely infeasible beyond a tiny number of juices. |
| Optimized (bitmask dynamic programming over 8 states) | O(n) with a small constant factor of 8 | O(1) | The expected answer, cleanly demonstrating a tiny bitmask DP state space. |

---

## Key Takeaways

The core idea is that with only 3 possible vitamins, every combination of coverage fits into a tiny bitmask state space of just 8 values, and tracking the minimum cost to reach every such combination, updated as each juice is processed, efficiently reveals the true minimum cost for full coverage.

### Common Mistakes

- Attempting to brute force every possible subset of juices directly, which becomes far too slow beyond a small number of juices.
- Forgetting to initialize the empty coverage combination's cost to 0, breaking the entire dynamic programming update chain.
- Not checking every already known coverage combination when processing a new juice, potentially missing some valid combination path.
- Forgetting to report negative 1 correctly when the full coverage combination remains unreachable after processing every juice.

### Edge Cases

| Case | Detail |
|---|---|
| No juice ever contains 1 of the 3 vitamins | Full coverage becomes permanently unreachable, correctly giving an answer of negative 1. |
| A single juice already contains all 3 vitamins | The full coverage combination is reached directly in a single step at that juice's own price. |
| Every juice contains only a single vitamin each | Achieving full coverage requires combining at least 3 different juices together. |
| Multiple juices offering identical vitamin coverage at different prices | Only the cheapest among them ever matters for any given coverage combination. |

### Interview Tips

This problem rewards immediately recognizing that a small, fixed number of binary attributes, here just 3 vitamins, naturally collapses into a tiny bitmask state space, turning what might look like an exponential subset selection problem into a simple linear dynamic programming pass. Clearly explaining why checking every existing coverage state against each new juice guarantees correctness demonstrates solid command of the bitmask DP technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were many more vitamin types instead of just 3, think about how the state space would grow exponentially with the number of vitamin types, potentially requiring a different approach for larger counts.  
>   
> If they say can you also report exactly which juices to buy, not just the minimum cost, think about tracking, alongside each coverage combination's cost, which juice was last used to reach it, then reconstructing the choices backward.  
>   
> If they say what if juices could also be sold in limited quantities, think about how this would introduce an additional dimension of tracking remaining juice counts alongside the coverage state.

### Interview Follow up Questions

- How would you also report exactly which juices should be purchased to achieve the minimum cost, not just the cost itself?
- What changes if there were more than 3 possible vitamin types, how would the approach need to scale?
- Can you explain why checking every existing coverage combination against each new juice is both necessary and sufficient for correctness?
- How would this problem change if each juice could only be purchased in limited quantity?

### Pattern Connections

- Bitmask dynamic programming generally, a powerful technique whenever a small, fixed number of binary attributes need to be tracked together.
- Set cover style problems, where combining several smaller sets to cover a full target set is the underlying goal.
- Small state space DP transitions, where the tiny number of possible states allows a straightforward full update pass per input item.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with a small constant factor of 8 for the coverage states, using O(1) additional space for the small DP table.

---

## Final Summary

- Pattern: bitmask dynamic programming, tracking the minimum cost for every one of 8 possible vitamin coverage combinations.
- Core Idea: with only 3 vitamins, every coverage combination fits into a tiny bitmask state space, updated efficiently as each juice is processed.
- Time: O(n) for the optimized method, compared to exponential time for the brute force.
- Space: O(1) for the optimized method, using only the small fixed size DP table.
- Most Important Observation: only the combined vitamin coverage matters, never which specific juices were chosen to reach it.
- Interview Difficulty: intermediate, a clean introduction to small state space bitmask dynamic programming.
- One line memory trick: track the minimum cost per vitamin coverage combination, update with each juice, read off the full coverage cost.

---

# Practice in the code editor

## Problem

A shop sells n kinds of juices. Each juice has a price c_i and contains some set of vitamins. There are three types of vitamins: A, B and C. Each juice contains one, two or all three of them.

Petya needs all three types of vitamins to stay healthy. He obtains a vitamin if he buys at least one juice containing it and drinks it.

Find the minimum total price of juices Petya has to buy to obtain all three vitamins. If no set of juices contains all three vitamins, report it.

Input format: The first line contains n, the number of juices. Each of the next n lines contains an integer c_i, the price of the juice, and a string s_i of 1 to 3 characters from A, B and C, the vitamins in it. Each letter appears in s_i at most once, in any order.

Output format: Print -1 if it is impossible to obtain all three vitamins. Otherwise print the minimum total price.

## Examples

**Example 1**

```
Input:  juices = [[5,"C"],[6,"B"],[16,"BAC"],[4,"A"]]
Output: 15
```

Buying the juices with C, B and A separately costs 5 + 6 + 4 = 15, which is cheaper than the single juice with all three vitamins for 16.
**Example 2**

```
Input:  juices = [[10,"AB"],[15,"BA"]]
Output: -1
```

No juice contains vitamin C, so the answer is -1.

## Constraints

- `1 <= n <= 1000`
- `1 <= c_i <= 10^5`
- `s_i consists of 1 to 3 distinct letters from A, B, C`

## Hints

<details><summary>Hint 1</summary>

With only 3 vitamins, coverage combinations fit into 8 states.

</details>

<details><summary>Hint 2</summary>

Track the minimum cost to reach every coverage state as a small DP table.

</details>

<details><summary>Hint 3</summary>

Process each juice, updating every reachable state by combining with its own coverage.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> price(n);
    vector<string> vitamins(n);
    for (int i = 0; i < n; i++) cin >> price[i] >> vitamins[i];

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
        int[] price = new int[n];
        String[] vitamins = new String[n];
        for (int i = 0; i < n; i++) { price[i] = sc.nextInt(); vitamins[i] = sc.next(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    juices = []
    for _ in range(n):
        parts = input().split()
        juices.append((int(parts[0]), parts[1]))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const juices = [];
for (let i = 0; i < n; i++) {
  const [price, vitamins] = lines[idx++].split(' ');
  juices.push([parseInt(price), vitamins]);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
5 C
6 B
16 BAC
4 A
```

Expected output:

```
15
```
**Test 2**

Input:

```
2
10 AB
15 BA
```

Expected output:

```
-1
```

