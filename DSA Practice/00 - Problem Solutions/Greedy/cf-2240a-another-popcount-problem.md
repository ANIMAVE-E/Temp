# Another Popcount Problem

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, bit-manipulation, math · Category: Greedy

> Construct exactly k non-negative integers with sum at most n, maximizing the total number of set bits, using a greedy bit level allocation sweep from the smallest bit position upward.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2240a-another-popcount-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2240a-another-popcount-problem

## Problem Statement

Given 2 integers, a total budget and a required count, construct exactly that many non-negative integers whose sum does not exceed the budget, maximizing the total number of set bits, meaning 1 bits, across all of them. Only the maximum possible total set bit count needs to be reported, not the actual numbers themselves.

![Distributing a limited budget across a fixed number of non-negative integers to maximize their combined count of set bits.](../images/cf-2240a-another-popcount-problem/1786356811506-801364740.png)

*Distributing a limited budget across a fixed number of non-negative integers to maximize their combined count of set bits.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a fixed count of non-negative integers with a bounded sum, maximizing the total number of set bits across all of them. |
| Input | The maximum allowed sum and the required count of integers, for multiple test cases. |
| Output | For each test case, the maximum possible total set bit count achievable. |
| Constraints | Both the budget and the required count can be as large as 1 million, across up to 1000 test cases. |
| Requirements | Every constructed integer must be non-negative, and the total sum across all of them must not exceed the given budget. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy bit level allocation, treating each binary bit position as an independently purchasable item, always buying the cheapest available bit positions first across every available slot. |
| Difficulty | Beginner |
| Tags | Greedy, Bit Manipulation, Math |
| Interview Focus | Recognizing that setting a particular bit position in any 1 of the available integers can be treated as an independent purchasable unit, since every integer can independently hold any subset of bit positions, and that buying the cheapest bit positions first, across as many of the available integers as the budget and count allow, is always optimal. |

---

## Understand the Problem

Every non-negative integer can be viewed as a collection of independently chosen bit positions, where including a given bit position costs exactly its positional value, meaning 1, 2, 4, 8, and so on, and contributes exactly 1 to that integer's total set bit count. Since there are a fixed number of integers available, each individual bit position can be independently included in at most 1 bit slot per integer, meaning across all available integers combined, a given bit position can be used at most as many times as there are integers. Maximizing the total set bit count then becomes a matter of choosing which bit positions to include, across all available integers, while respecting the overall budget.

> **A Simple Way to Picture This**
> 
> Picture every bit position, starting from the smallest, as a purchasable item with a fixed price. Cheaper items give more total set bits per unit of budget spent, so buying the cheapest items first, and buying as many of them as both the budget and the available integer count allow, gives the best overall result.

---

## Understand with Examples

### Example: budget 6 with exactly 2 required integers

Setting the smallest bit position, worth 1, in both of the 2 available integers costs 2 total and contributes 2 to the total set bit count, leaving a remaining budget of 4. Setting the next bit position, worth 2, in both integers costs 4 total, exactly using up the remaining budget, and contributes 2 more to the total set bit count. This produces a total set bit count of 4, matching the pair of integers 3 and 3, since each equals binary 11, contributing 2 set bits each.

![Buying the cheapest bit position first across all available integers, then the next cheapest, correctly builds up the maximum total set bit count.](../images/cf-2240a-another-popcount-problem/1786356814275-18215381.png)

*Buying the cheapest bit position first across all available integers, then the next cheapest, correctly builds up the maximum total set bit count.*

### Example: budget 2 with exactly 1 required integer

With only a single integer available, setting the smallest bit position, worth 1, costs 1 and contributes 1 to the total set bit count, leaving a remaining budget of 1. Since only 1 integer slot exists and it has already used the smallest bit position, the next bit position, worth 2, cannot be afforded without exceeding the original budget of 2, so the process stops, giving a final total set bit count of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any non-negative integer's total set bit count equals the number of independently chosen bit positions it includes, each with its own fixed positional cost.  
>   
> Observation 2: since a fixed number of integers are available, any single bit position can be independently included in at most that many of them at once, 1 use per available integer.  
>   
> Observation 3: including the smallest available bit position always contributes exactly 1 to the total set bit count for a cost of exactly 1, the best possible cost to benefit ratio among all bit positions.  
>   
> Observation 4: processing bit positions from smallest to largest, and at each position including it in as many of the available integers as both the remaining budget and the available integer count allow, always yields the maximum possible total set bit count.  
>   
> Observation 5: this process naturally terminates once the remaining budget can no longer afford even a single unit of the current bit position's cost.

![Processing bit positions from smallest to largest, buying as many as the remaining budget and available integer count allow at each step, builds the optimal answer.](../images/cf-2240a-another-popcount-problem/1786356816318-317313546.png)

*Processing bit positions from smallest to largest, buying as many as the remaining budget and available integer count allow at each step, builds the optimal answer.*

This turns the problem into a straightforward greedy sweep over bit positions from smallest to largest, at each step buying as many units of that bit position as both the remaining budget and the available integer count allow.

---

## Brute Force Solution

A brute force approach might try every possible way of splitting the budget across the required number of integers, computing the total set bit count for each split and keeping the best one found, but the number of possible splits grows explosively even for fairly small budgets and integer counts.

### Step by step algorithm

- Generate every possible way of splitting the available budget across the required number of integers, respecting the total budget constraint.
- For each generated split, compute the total set bit count by summing the set bit count of every individual integer in that split.
- Keep track of the best total set bit count found across every generated split.
- Report the best total set bit count found once every split has been considered.

![Trying every possible way of splitting the budget across the required integers becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-2240a-another-popcount-problem/1786356818150-817069675.png)

*Trying every possible way of splitting the budget across the required integers becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(n, k):
    best = 0

    def recurse(idx, remaining, current_total):
        nonlocal best
        if idx == k:
            best = max(best, current_total)
            return
        for value in range(remaining + 1):
            recurse(idx + 1, remaining - value, current_total + bin(value).count("1"))

    recurse(0, n, 0)
    return best
```

**java**

```java
static int bruteForce(int n, int k) {
    // Recursively try every possible way of splitting n across
    // k integers, tracking the best total set bit count.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k) {
    // Recursively try every possible way of splitting n across
    // k integers, tracking the best total set bit count.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every possible value for each of the required integers is tried directly, guaranteeing the correct answer is eventually checked.
- The total set bit count is tracked and compared across every generated split to find the best one.
- This approach only works correctly on very small budgets and integer counts, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of ways to split even a modest budget across a handful of integers grows explosively, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 1 million for both the budget and the integer count.

> **Time and Space Complexity**
> 
> Time: grows explosively, far worse than exponentially, with both the budget and the required integer count.  
> Space: proportional to the recursion depth, though the search itself remains impractically slow regardless.

This motivates the greedy bit level allocation approach, which processes only the small number of relevant bit positions directly rather than searching through every possible split.

---

## Optimize the Solution

Sweep through bit positions from smallest to largest, and at each bit position, include it in as many of the available integers as both the remaining budget and the available integer count allow, accumulating the total set bit count as you go.

- Start with the full budget available and the smallest bit position, worth 1.
- At each bit position, determine how many of the available integers could afford this bit position given the remaining budget, capped at the total required integer count.
- Add that count to the running total set bit count, and subtract the corresponding cost from the remaining budget.
- Move to the next larger bit position and repeat, stopping once the remaining budget can no longer afford even a single unit of the current bit position's cost.
- Report the final accumulated total set bit count.

---

## Optimized Solution

### Dry run for budget 6 with exactly 2 required integers

At the smallest bit position, worth 1, both of the 2 available integers can afford it, costing 2 total and contributing 2 to the running total, leaving a remaining budget of 4. At the next bit position, worth 2, both integers can again afford it, costing 4 total and contributing 2 more to the running total, leaving a remaining budget of 0. Since the remaining budget is now 0, the process stops, giving a final total set bit count of 4.

### Why This Works

Since every non-negative integer can independently hold any subset of bit positions, and a fixed number of integers are available, each bit position can be independently used at most once per available integer. Because the smallest bit positions always offer the best possible cost to benefit ratio, always buying the cheapest available bit position first, across as many of the available integers as both the remaining budget and the integer count allow, never wastes budget on a worse option while a cheaper one remains affordable, correctly building up the maximum possible total set bit count.

![Always buying the cheapest available bit position first, across as many integers as possible, correctly maximizes the total set bit count.](../images/cf-2240a-another-popcount-problem/1786356819785-750037086.png)

*Always buying the cheapest available bit position first, across as many integers as possible, correctly maximizes the total set bit count.*

### Code walkthrough

**python**

```python
def solve(n, k):
    total = 0
    remaining = n
    bit_position = 0

    while remaining > 0:
        cost = 1 << bit_position
        if cost > remaining:
            break
        count = min(k, remaining // cost)
        total += count
        remaining -= count * cost
        bit_position += 1

    return total
```

**java**

```java
static long solve(long n, long k) {
    long total = 0;
    long remaining = n;
    int bitPosition = 0;

    while (remaining > 0) {
        long cost = 1L << bitPosition;
        if (cost > remaining) break;
        long count = Math.min(k, remaining / cost);
        total += count;
        remaining -= count * cost;
        bitPosition++;
    }

    return total;
}
```

**cpp**

```cpp
long long solve(long long n, long long k) {
    long long total = 0;
    long long remaining = n;
    int bitPosition = 0;

    while (remaining > 0) {
        long long cost = 1LL << bitPosition;
        if (cost > remaining) break;
        long long count = min(k, remaining / cost);
        total += count;
        remaining -= count * cost;
        bitPosition++;
    }

    return total;
}
```

---

## Further Optimization (If Possible)

Since the remaining budget is guaranteed to be at most around 1 million, the number of relevant bit positions to sweep through never exceeds around 20, making this greedy bit level allocation already extremely fast, with each test case handled in a small constant number of steps regardless of the exact budget or integer count.

> **Why There Is Only One Real Rule Here**
> 
> Since the greedy sweep already processes only the small number of relevant bit positions directly, and always makes the locally optimal choice at each step, there is no further meaningful optimization needed beyond this direct approach.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible split) | Grows explosively with the budget and integer count | Proportional to recursion depth | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy bit level allocation | O(number of relevant bit positions) per test case | O(1) | The expected and correct approach, directly exploiting the independent nature of each bit position. |

---

## Key Takeaways

The core idea is that every bit position can be treated as an independently purchasable unit, with the cheapest bit positions always offering the best possible cost to benefit ratio, so always buying the cheapest available bit position first, across as many of the available integers as possible, correctly maximizes the total set bit count.

### Common Mistakes

- Forgetting to cap the number of integers that can use a given bit position at the total required integer count, not just at what the remaining budget alone would allow.
- Forgetting to stop the sweep once the remaining budget can no longer afford even a single unit of the current bit position's cost.
- Using a fixed number of bit positions instead of stopping dynamically once the remaining budget is exhausted, potentially wasting time on irrelevant bit positions.
- Confusing the required integer count with the budget itself when computing how many integers can afford a given bit position.

### Edge Cases

| Case | Detail |
|---|---|
| Required integer count at least as large as the budget | Correctly results in a total set bit count exactly equal to the budget, achieved by using that many single unit integers. |
| Required integer count of exactly 1 | Correctly reduces to finding the maximum set bit count of a single integer not exceeding the budget. |
| Very large budget with a very small required integer count | Correctly handled, since the greedy sweep naturally caps usage at the required integer count for every bit position. |
| Budget and integer count both at their maximum allowed values | Still efficiently handled, since the sweep only ever processes around 20 relevant bit positions. |

### Interview Tips

This problem rewards recognizing that a seemingly numeric optimization problem can be reframed as an independent per bit position allocation problem, where each bit position behaves like its own purchasable item with a fixed cost and benefit. Clearly explaining why buying cheaper bit positions first is always at least as good as buying more expensive ones, using a straightforward exchange argument, demonstrates strong greedy reasoning skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to output the actual constructed integers, not just the total set bit count, think about how the same greedy sweep could be adapted to explicitly assign each purchased bit position to a specific integer.  
>   
> If they say what if integers were required to be strictly positive instead of non-negative, think about how this would only affect integers that would otherwise end up as 0, requiring a small adjustment to the allocation.  
>   
> If they say can you prove that this greedy approach is truly optimal, think through a clean exchange argument showing that swapping a chosen expensive bit position for an available cheaper one can never decrease the total set bit count.

### Interview Follow up Questions

- How would you adapt this approach to also output the actual constructed integers, not just the total set bit count?
- How would the approach change if integers were required to be strictly positive instead of non-negative?
- Can you prove why always buying the cheapest available bit position first is guaranteed to be optimal?
- How would this approach need to change if the required integer count could itself be extremely large, far beyond the budget?

### Pattern Connections

- Greedy bit level allocation, a useful technique whenever a problem can be decomposed into independently purchasable binary bit positions with fixed costs and benefits.
- Exchange argument reasoning, a broadly important technique for proving that a straightforward greedy choice is truly optimal.
- Treating a numeric construction problem as an independent per unit allocation problem, a common reframing technique across many greedy algorithm problems.

> **Complexity Summary**
> 
> The greedy bit level allocation approach runs in O(number of relevant bit positions) time per test case, which never exceeds around 20 given this problem's constraints, using O(1) additional space.

---

## Final Summary

- Pattern: greedy bit level allocation, treating each bit position as an independently purchasable unit.
- Core Idea: always buy the cheapest available bit position first, across as many of the available integers as both the remaining budget and the integer count allow.
- Time: O(number of relevant bit positions) per test case, a small constant given this problem's constraints.
- Space: O(1) additional space beyond the input itself.
- Most Important Observation: a given bit position can be independently used by at most as many integers as are available, making cheaper bit positions always the best value.
- Interview Difficulty: beginner, a clean introduction to reframing a numeric optimization as an independent per bit position allocation.
- One line memory trick: buy the cheapest bit first, across as many integers as you can afford, then move to the next bit.

---

# Practice in the code editor

## Problem

You are given two integers n and k. Construct a sequence a_1, a_2, ..., a_k of k non-negative integers such that:
- a_1 + a_2 + ... + a_k <= n;
- popcount(a_1) + popcount(a_2) + ... + popcount(a_k) is as large as possible.

Here popcount(x) is the number of 1 bits in the binary representation of x. For example, popcount(6) = 2 because 6 is 110 in binary, and popcount(0) = 0.

The sequence must contain exactly k numbers, but any of them may be 0, and the sum does not have to be exactly n. Output only the maximum possible total popcount, not the sequence itself.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and k.

Output format: For each test case print one line with a single integer, the maximum possible value of popcount(a_1) + ... + popcount(a_k).

## Examples

**Example 1**

```
Input:  t = 6
(n, k) = (2, 1)
(n, k) = (3, 1)
(n, k) = (6, 2)
(n, k) = (14142, 137205)
(n, k) = (1000000, 100)
(n, k) = (1000000, 1000000)
Output: 1
2
4
14142
1322
1000000
```

Test 1: with one number and sum at most 2, the options are 0, 1 and 2, whose popcounts are 0, 1 and 1, so the answer is 1.
Test 2: the single number 3 = 11 in binary has popcount 2.
Test 3: the sequence [3, 3] has sum 6 and total popcount 2 + 2 = 4, the maximum.
Test 4: k = 137205 is larger than n = 14142, so we can use 14142 numbers equal to 1 and the rest 0, for a total popcount of 14142.

## Constraints

- `1 <= t <= 10^3`
- `1 <= n, k <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Each bit position can be treated as an independently purchasable unit with a fixed cost.

</details>

<details><summary>Hint 2</summary>

A given bit position can be used by at most k integers at once, since there are only k integers.

</details>

<details><summary>Hint 3</summary>

Always buy the cheapest available bit position first, across as many integers as the budget allows.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        long long n, k;
        cin >> n >> k;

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
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong();
            long k = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const [n, k] = lines[i].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
2 1
3 1
6 2
14142 137205
1000000 100
1000000 1000000
```

Expected output:

```
1
2
4
14142
1322
1000000
```

