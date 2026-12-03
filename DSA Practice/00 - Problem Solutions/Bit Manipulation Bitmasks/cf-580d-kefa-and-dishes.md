# Kefa and Dishes

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: bitmasks, dp · Category: Bit Manipulation Bitmasks

> Maximize satisfaction from eating exactly m distinct dishes with consecutive-pair bonus rules, using bitmask dynamic programming over subsets tracking the last dish chosen.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-580d-kefa-and-dishes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-580d-kefa-and-dishes

## Problem Statement

There are n dishes on a menu, and Kefa wants to eat exactly m of them, each dish chosen at most once. Dish i alone gives a[i] units of satisfaction. There are also k bonus rules, each saying that eating dish x immediately before dish y, with nothing in between, adds an extra c units of satisfaction. Find the maximum total satisfaction achievable by choosing an ordered sequence of m distinct dishes.

![Every choice of next dish depends only on which dishes have already been eaten and which dish was eaten most recently.](../images/cf-580d-kefa-and-dishes/1786263776172-982102743.png)

*Every choice of next dish depends only on which dishes have already been eaten and which dish was eaten most recently.*

| Field | Detail |
|---|---|
| Problem Summary | Choose an ordered sequence of m distinct dishes out of n, maximizing total satisfaction including bonus rules for specific consecutive pairs. |
| Input | Integers n, m, k, the satisfaction values, and k bonus rules. |
| Output | The maximum achievable total satisfaction. |
| Constraints | n is up to 18, and satisfaction and bonus values are up to 1000000000. |
| Requirements | No dish may be chosen more than once, and exactly m dishes must be eaten in total. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask dynamic programming over subsets with a last-chosen-element dimension. |
| Difficulty | Advanced |
| Tags | Bitmasks, DP |
| Interview Focus | Recognizing that since n is small, every possible subset of chosen dishes can be represented as a bitmask, and combined with tracking the most recently eaten dish, this captures exactly the information needed to apply bonus rules correctly. |

---

## Understand the Problem

The total satisfaction from a sequence of dishes depends on which dishes were chosen, and also on the exact order they were eaten in, since bonus rules only apply between dishes eaten immediately next to each other. Since n is capped at just 18, every possible subset of dishes can be represented directly as a bitmask, and tracking which specific dish was eaten most recently, alongside the subset already chosen, captures exactly enough information to correctly extend the sequence with the next dish.

> **A Simple Way to Picture This**
> 
> Picture building a tasting menu one course at a time, where the very last course served determines whether the next course you add triggers a special pairing bonus. Since there are only a handful of possible dishes, keeping track of which specific combination has already been served, together with which dish was served most recently, is enough information to decide the best possible next course to add.

---

## Understand with Examples

### Example: n = 2, m = 2, dishes with satisfaction 1 and 1, rule: dish 2 before dish 1 gives bonus 1

Trying the order dish 2 followed by dish 1, the base satisfaction is 1 plus 1, which is 2, and since dish 2 comes immediately before dish 1, the bonus rule applies, adding 1 more, giving a total of 3, matching the expected output. Trying the reverse order, dish 1 followed by dish 2, gives the same base satisfaction of 2, but the bonus rule does not apply in that direction, giving only 2 total, worse than the first ordering.

![Trying different orderings of the same set of dishes can trigger different bonus rules, changing the total satisfaction achieved.](../images/cf-580d-kefa-and-dishes/1786263778598-690443774.png)

*Trying different orderings of the same set of dishes can trigger different bonus rules, changing the total satisfaction achieved.*

### Example: n = 4, m = 3, dishes 1 2 3 4, rules: dish 2 before dish 1 gives bonus 5, dish 3 before dish 4 gives bonus 2

Choosing the sequence dish 4, then dish 2, then dish 1 gives a base satisfaction of 4 plus 2 plus 1, which is 7, plus the bonus of 5 for dish 2 coming immediately before dish 1, giving a total of 12, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since n is capped at 18, every possible subset of chosen dishes can be represented directly as a bitmask, with one bit per dish indicating whether it has been eaten.  
>   
> Observation 2: bonus rules only ever depend on which specific dish was eaten immediately before the current one, so tracking the most recently eaten dish alongside the chosen subset captures exactly the information needed to correctly apply any relevant bonus when adding the next dish.  
>   
> Observation 3: define a state as a pair of the current subset of chosen dishes and the last dish eaten, storing the maximum satisfaction achievable to reach that exact state.  
>   
> Observation 4: transitioning from one state to another by adding a new, not-yet-chosen dish updates the satisfaction by that dish's own value, plus any bonus that applies between the previous last dish and this new one, and the final answer is the best value found across every state whose subset size equals exactly m.

![Each state combines a subset of chosen dishes with the last dish eaten, capturing exactly what is needed to apply bonus rules correctly.](../images/cf-580d-kefa-and-dishes/1786263780332-160096549.png)

*Each state combines a subset of chosen dishes with the last dish eaten, capturing exactly what is needed to apply bonus rules correctly.*

This turns the whole problem into a dynamic program over pairs of a subset bitmask and a last-chosen dish, transitioning by adding one new dish at a time and tracking the best satisfaction achievable at every state.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible ordered sequence of m distinct dishes directly, compute the total satisfaction for each, and track the largest one found.

### Step by step algorithm

- Generate every possible ordered sequence of m distinct dishes chosen from the n available dishes.
- For each sequence, sum the base satisfaction of every dish included.
- Add any bonus satisfaction for every consecutive pair in the sequence that matches a given rule.
- Track and report the largest total satisfaction found across every possible sequence.

![Trying every possible ordered sequence of dishes directly finds the true maximum, but at overwhelming cost.](../images/cf-580d-kefa-and-dishes/1786263782003-335498068.png)

*Trying every possible ordered sequence of dishes directly finds the true maximum, but at overwhelming cost.*

**python**

```python
from itertools import permutations


def brute_force(n, m, a, bonus, dishes_range):
    best = 0
    for combo in permutations(dishes_range, m):
        total = sum(a[d] for d in combo)
        for i in range(len(combo) - 1):
            total += bonus[combo[i]][combo[i + 1]]
        best = max(best, total)
    return best
```

**java**

```java
static long bruteForce(int n, int m, long[] a, long[][] bonus) {
    // Try every possible ordered sequence of m distinct dishes,
    // summing base satisfaction plus any applicable bonuses.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int m, vector<long long>& a, vector<vector<long long>>& bonus) {
    // Try every possible ordered sequence of m distinct dishes,
    // summing base satisfaction plus any applicable bonuses.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

### Why the code is written this way

- Every possible ordered sequence of exactly m distinct dishes is generated directly, covering every conceivable choice and ordering.
- The base satisfaction and every applicable bonus are summed exactly as the problem defines them.
- The largest total found across every sequence is tracked as the final answer.

---

## Analyze the Brute Force

This method is correct, since it checks every possible ordered sequence directly. But the number of such sequences grows extremely fast, involving both choosing which m dishes to use and every possible ordering among them, making this approach entirely infeasible once n and m grow beyond just a handful of dishes.

> **Time and Space Complexity**
> 
> Time: O(n factorial divided by n minus m factorial, times m), infeasible for n close to 18.  
> Space: O(m) per candidate sequence.

The brute force wastes enormous effort recomputing overlapping partial sequences from scratch, when a dynamic program tracking just the chosen subset and the last dish eaten can reuse shared partial results across many different sequences at once.

---

## Optimize the Solution

Build a dynamic program over states consisting of a chosen subset bitmask and the last dish eaten, transitioning by adding one new dish at a time.

- Initialize a state for every single dish chosen alone, with satisfaction equal to that dish's own base value.
- For every state consisting of a subset and a last dish, try extending it by adding any dish not yet in the subset, updating a new state with the added satisfaction and any applicable bonus.
- Process states in order of increasing subset size, ensuring every transition builds on already-computed smaller states.
- Once every state has been processed, report the largest satisfaction found among every state whose subset size equals exactly m.

---

## Optimized Solution

### Dry run for n = 4, m = 3, dishes 1 2 3 4, rules: dish 2 before dish 1 gives bonus 5, dish 3 before dish 4 gives bonus 2

Starting from the state representing just dish 4 chosen alone, with satisfaction 4, extending to add dish 2 gives a state representing dishes 4 and 2, ending on dish 2, with satisfaction 4 plus 2, which is 6, since no bonus applies between 4 and 2. Extending further to add dish 1 gives a state representing dishes 4, 2, and 1, ending on dish 1, with satisfaction 6 plus 1, plus the bonus of 5 for dish 2 immediately before dish 1, giving a total of 12. Checking every other state with exactly 3 dishes chosen confirms none reaches a higher total, matching the expected answer.

### Why This Works

Since bonus rules only ever depend on the immediately preceding dish, tracking the last chosen dish alongside the subset of dishes already used captures every piece of information needed to correctly evaluate any future extension of the sequence. Because subsets naturally grow one dish at a time, processing states from smaller subsets to larger ones guarantees that every transition only ever builds on already fully computed results, correctly accumulating the best possible satisfaction at every stage.

![Extending each state by one dish at a time, tracking the last dish chosen, correctly accumulates the best possible satisfaction.](../images/cf-580d-kefa-and-dishes/1786263784051-192781082.png)

*Extending each state by one dish at a time, tracking the last dish chosen, correctly accumulates the best possible satisfaction.*

### Code walkthrough

**python**

```python
def solve(n, m, a, bonus):
    NEG = float("-inf")
    dp = [[NEG] * n for _ in range(1 << n)]
    for i in range(n):
        dp[1 << i][i] = a[i]

    best = 0
    for mask in range(1, 1 << n):
        pc = bin(mask).count("1")
        for last in range(n):
            if dp[mask][last] == NEG:
                continue
            if pc == m:
                best = max(best, dp[mask][last])
                continue
            for nxt in range(n):
                if mask & (1 << nxt):
                    continue
                new_mask = mask | (1 << nxt)
                value = dp[mask][last] + a[nxt] + bonus[last][nxt]
                if value > dp[new_mask][nxt]:
                    dp[new_mask][nxt] = value
    return best
```

**java**

```java
static long solve(int n, int m, long[] a, long[][] bonus) {
    long NEG = Long.MIN_VALUE / 2;
    long[][] dp = new long[1 << n][n];
    for (long[] row : dp) Arrays.fill(row, NEG);
    for (int i = 0; i < n; i++) dp[1 << i][i] = a[i];

    long best = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int pc = Integer.bitCount(mask);
        for (int last = 0; last < n; last++) {
            if (dp[mask][last] == NEG) continue;
            if (pc == m) { best = Math.max(best, dp[mask][last]); continue; }
            for (int nxt = 0; nxt < n; nxt++) {
                if ((mask & (1 << nxt)) != 0) continue;
                int newMask = mask | (1 << nxt);
                long value = dp[mask][last] + a[nxt] + bonus[last][nxt];
                if (value > dp[newMask][nxt]) dp[newMask][nxt] = value;
            }
        }
    }
    return best;
}
```

**cpp**

```cpp
long long solve(int n, int m, vector<long long>& a, vector<vector<long long>>& bonus) {
    const long long NEG = LLONG_MIN / 2;
    vector<vector<long long>> dp(1 << n, vector<long long>(n, NEG));
    for (int i = 0; i < n; i++) dp[1 << i][i] = a[i];

    long long best = 0;
    for (int mask = 1; mask < (1 << n); mask++) {
        int pc = __builtin_popcount(mask);
        for (int last = 0; last < n; last++) {
            if (dp[mask][last] == NEG) continue;
            if (pc == m) { best = max(best, dp[mask][last]); continue; }
            for (int nxt = 0; nxt < n; nxt++) {
                if (mask & (1 << nxt)) continue;
                int newMask = mask | (1 << nxt);
                long long value = dp[mask][last] + a[nxt] + bonus[last][nxt];
                if (value > dp[newMask][nxt]) dp[newMask][nxt] = value;
            }
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since there are 2 raised to the n possible subsets, each paired with up to n possible last dishes, and each state tries up to n possible extensions, the total work is proportional to 2 raised to the n times n squared. With n capped at 18, this comfortably fits within the time limit, and there is no meaningful way to reduce this further, since every reachable state genuinely needs to be considered to guarantee correctness.

> **Why There Is Only One Real Rule Here**
> 
> Once the state space is defined correctly, the dynamic program already visits every state and transition exactly once. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordered sequence) | O(n factorial divided by n minus m factorial, times m) | O(m) per sequence | Correct but infeasible for anything beyond a handful of dishes. |
| Optimized (bitmask DP with last-chosen tracking) | O(2 raised to n times n squared) | O(2 raised to n times n) | The expected answer, exploiting the small cap on n. |

---

## Key Takeaways

The core idea is that a small cap on n allows every subset of chosen dishes to be represented as a bitmask, and tracking the last chosen dish alongside this subset captures exactly enough information to correctly apply bonus rules while reusing shared partial results across many possible sequences.

### Common Mistakes

- Forgetting to track the last chosen dish, which is essential for correctly applying bonus rules on future transitions.
- Not stopping the search at exactly m chosen dishes, either overshooting or undershooting the required count.
- Applying a bonus rule in the wrong direction, confusing which dish must come immediately before the other.
- Using a data type too small to hold the total satisfaction, since values can reach the billions even before summing multiple dishes.

### Edge Cases

| Case | Detail |
|---|---|
| m equals n | Every dish must be included, and the dynamic program still finds the best possible ordering among all of them. |
| k equals 0 | No bonus rules exist, and the answer is simply the sum of the m largest satisfaction values. |
| m equals 1 | The answer is simply the single largest satisfaction value among all dishes, with no bonuses possible. |
| Every bonus value is 0 | Bonuses never actually help, and the answer reduces to selecting the best combination of base satisfaction values. |

### Interview Tips

This problem rewards recognizing that a small upper bound on n, just 18, is a strong signal to consider bitmask dynamic programming, since every subset can be represented directly as an integer. Explaining clearly why the last chosen dish must be tracked alongside the subset, not just the subset alone, demonstrates a solid grasp of exactly what information a correct dynamic programming state needs to capture.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if bonus rules could depend on more than just the immediately preceding dish, think about how the state would need to expand to track additional recent history, quickly becoming impractical.  
>   
> If they say can you also reconstruct the actual optimal sequence of dishes, not just the total satisfaction, think about storing backpointers alongside each dynamic programming state.  
>   
> If they say what if n were much larger, think about how the bitmask approach would need to be replaced entirely, since the number of possible subsets would explode far beyond feasibility.

### Interview Follow up Questions

- How would you reconstruct the actual optimal sequence of dishes, not just the total satisfaction achieved?
- What changes if bonus rules could depend on more than just the immediately preceding dish?
- Can you reduce the memory usage of this dynamic program if n were slightly larger than currently allowed?
- How would you solve this if dishes could also be repeated, contrary to the original constraint?

### Pattern Connections

- Bitmask dynamic programming problems, a foundational technique whenever a small upper bound on n allows subsets to be represented directly as integers.
- Traveling salesman style problems, where tracking a subset visited alongside the current position is the classic state design.
- Sequence dependent bonus problems, where an additional state dimension is needed to correctly capture information about recent history.

> **Complexity Summary**
> 
> The optimized method runs in O(2 raised to n times n squared) time and O(2 raised to n times n) space, fully practical given the small cap on n.

---

## Final Summary

- Pattern: bitmask dynamic programming over subsets with a last-chosen-element dimension.
- Core Idea: with n capped small, every subset of chosen dishes can be a bitmask, and tracking the last dish chosen alongside it captures exactly what is needed to apply bonus rules correctly.
- Time: O(2 raised to n times n squared) for the optimized method. Factorial growth for the brute force.
- Space: O(2 raised to n times n) for the optimized method.
- Most Important Observation: bonus rules only depend on the immediately preceding dish, so tracking just the last choice alongside the subset is sufficient.
- Interview Difficulty: hard, a classic and highly reusable example of bitmask dynamic programming with an extra state dimension.
- One line memory trick: track subset plus last dish, extend one dish at a time, answer is the best value at exactly m dishes chosen.

---

# Practice in the code editor

## Problem

When Kefa came to the restaurant and sat at a table, the waiter immediately brought him the menu. There were n dishes. Kefa knows that he needs exactly m dishes. But he does not want to order the same dish twice, so that he can taste as many dishes as possible.

Kefa knows that the i-th dish gives him a_i units of satisfaction. But some dishes do not go well together and some dishes go very well together. Kefa set himself k rules of eating food of the following type: if he eats dish x exactly before dish y (there should be no other dishes between x and y), then his satisfaction level rises by c.

Of course, Kefa wants to get the maximum possible satisfaction from going to the restaurant. Help him choose and order the dishes.

Notes:
- Kefa eats exactly m distinct dishes, and the order in which he eats them matters, because rules only apply to dishes eaten one right after the other.
- A rule (x, y, c) applies only when x is eaten directly before y. Eating y directly before x does not trigger it.
- No two rules have the same pair (x, y).
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains three integers n, m and k separated by spaces. The second line contains n integers a_1, a_2, ..., a_n, the satisfaction of each dish. Each of the next k lines contains three integers x, y and c describing one rule.

Output format:
Print a single integer, the maximum total satisfaction Kefa can get.

## Examples

**Example 1**

```
Input:  n = 2, m = 2, k = 1, a = [1,1], rules = [[2,1,1]]
Output: 3
```

Eat dish 2 and then dish 1. The dishes give 1 + 1 = 2, and the rule (2, 1, 1) adds 1 more because dish 2 is eaten right before dish 1. The total is 3.
**Example 2**

```
Input:  n = 4, m = 3, k = 2, a = [1,2,3,4], rules = [[2,1,5],[3,4,2]]
Output: 12
```

Eat dishes 4, 2, 1 in this order. The dishes give 4 + 2 + 1 = 7 and eating dish 2 right before dish 1 adds 5, for a total of 12. Using the other rule, for example 2, 3, 4, only gives 2 + 3 + 4 + 2 = 11.

## Constraints

- `1 <= m <= n <= 18`
- `0 <= k <= n * (n - 1)`
- `0 <= a_i <= 10^9`
- `1 <= x, y <= n`
- `0 <= c <= 10^9`
- `No two rules have the same pair (x, y)`

## Hints

<details><summary>Hint 1</summary>

With n capped at 18, every subset of chosen dishes can be represented as a bitmask.

</details>

<details><summary>Hint 2</summary>

Track a state as (subset chosen, last dish eaten), since bonus rules only depend on the immediately preceding dish.

</details>

<details><summary>Hint 3</summary>

Transition by adding one new dish at a time; the answer is the best value among states with exactly m dishes chosen.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, k;
    cin >> n >> m >> k;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;
    vector<vector<long long>> bonus(n, vector<long long>(n, 0));
    for (int i = 0; i < k; i++) {
        int x, y; long long c;
        cin >> x >> y >> c;
        bonus[x-1][y-1] = c;
    }

    // Write your solution here.
    // Bitmask DP: dp[mask][last] = max satisfaction.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt(), k = sc.nextInt();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        long[][] bonus = new long[n][n];
        for (int i = 0; i < k; i++) {
            int x = sc.nextInt() - 1, y = sc.nextInt() - 1;
            long c = sc.nextLong();
            bonus[x][y] = c;
        }

        // Write your solution here.
        // Bitmask DP: dp[mask][last] = max satisfaction.
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))
    bonus = [[0]*n for _ in range(n)]
    for _ in range(k):
        x, y, c = map(int, input().split())
        bonus[x-1][y-1] = c

    # Write your solution here.
    # Bitmask DP: dp[mask][last] = max satisfaction.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, k] = lines[idx++].split(' ').map(Number);
const a = lines[idx++].split(' ').map(Number);
const bonus = Array.from({length: n}, () => new Array(n).fill(0));
for (let i = 0; i < k; i++) {
  const [x, y, c] = lines[idx++].split(' ').map(Number);
  bonus[x-1][y-1] = c;
}

// Write your solution here.
// Bitmask DP: dp[mask][last] = max satisfaction.

```

## Sample test cases

**Test 1**

Input:

```
2 2 1
1 1
2 1 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
4 3 2
1 2 3 4
2 1 5
3 4 2
```

Expected output:

```
12
```

