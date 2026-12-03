# War Strategy

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: binary-search, greedy, math, two-pointers · Category: Binary Search

> Find the maximum number of bases fortified after m days of relaying soldiers outward from a home base, using binary search over the total achievable spread.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1373c-war-strategy  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1373c-war-strategy

## Problem Statement

There are n bases in a line, with base k as your home base, starting with a single soldier there. Each day, you choose one base and move any number of its soldiers, all in the same direction, to the neighboring base on the left or the right, staying within the line. Then a fresh soldier appears at base k, arriving too late to be part of that day's move. Given m days, find the maximum number of bases that end up with at least one soldier by the end of day m.

![Every day, you may relay soldiers from exactly one base in one direction, then a new soldier always appears at home.](../images/cf-1373c-war-strategy/1786229212885-735450285.png)

*Every day, you may relay soldiers from exactly one base in one direction, then a new soldier always appears at home.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum number of bases holding at least one soldier after m days, moving soldiers from one base per day and gaining a fresh soldier at home every day. |
| Input | Several test cases, each with n, m, and k, the number of bases, the number of days, and the home base index. |
| Output | For each test case, the maximum number of fortified bases achievable. |
| Constraints | n is up to 100000, m is up to 1000000000, and the sum of n across test cases is bounded. |
| Requirements | Only one base may be ordered to move soldiers each day, and all of its chosen soldiers must move in the same direction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search on the answer over a monotonic cost function. |
| Difficulty | Advanced |
| Tags | Binary Search, Greedy, Two Pointers, Math |
| Interview Focus | Recognizing that the minimum number of days needed to reach a certain total spread grows predictably, letting binary search replace an otherwise complicated simulation. |

---

## Understand the Problem

Reaching a base far from home is not as simple as just walking a soldier there step by step, since moving a soldier away from an intermediate base leaves that base empty again unless it gets refilled later. Making sure every base along the way stays occupied at the very end requires carefully building up extra soldiers at each stepping stone before pushing further outward, which costs additional days beyond just the raw distance.

> **A Simple Way to Picture This**
> 
> Picture a bucket brigade passing water outward from a well. Simply passing one bucket all the way to the far end leaves every bucket along the way empty once it has been passed forward. To keep every station wet at the end, each station needs its own dedicated top-up, which costs extra trips beyond just reaching the farthest point.

---

## Understand with Examples

### Example: n = 3, m = 1, k = 3

The home base is the rightmost one, so only leftward expansion is possible. On the single available day, the initial soldier at base 3 moves to base 2. At the end of the day, a new soldier appears at base 3. Now both base 2 and base 3 hold a soldier, giving 2 fortified bases, which matches the expected answer.

![With only one day available, the single move reaches exactly one base away from home.](../images/cf-1373c-war-strategy/1786229215090-98540804.png)

*With only one day available, the single move reaches exactly one base away from home.*

### Example: n = 7, m = 7, k = 4

Here the home base sits in the middle, with 3 bases available on each side. Splitting the 7 days between reaching 3 bases on one side and 2 bases on the other, using a carefully staged build-up-then-push strategy on each side, results in bases spanning from 3 to the left through 2 to the right, plus the home base itself, giving 6 fortified bases in total, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: reaching a distance b in a single direction while keeping every base from home up to that distance occupied at the end requires building up extra soldiers at each stepping stone before advancing further, which costs 2 times b minus 1 days for b at least 1, rather than just b days.  
>   
> Observation 2: when spreading in both directions at once, the two sides can share some of that build-up efficiency, since a day spent building up supply for one side does not stop supply for the other side from accumulating for free at home in the meantime.  
>   
> Observation 3: reaching a on the left and b on the right together costs exactly a plus b plus the larger of a and b, minus 1, whenever at least one of a or b is positive.  
>   
> Observation 4: since this combined cost only ever grows as the total reach a plus b grows, and grows fastest when the reach is unbalanced between the two sides, the largest achievable total reach within a day budget can be found by searching over possible total reach values.

![Balancing the reach between both directions keeps the combined cost as low as possible for a given total spread.](../images/cf-1373c-war-strategy/1786229216693-189450631.png)

*Balancing the reach between both directions keeps the combined cost as low as possible for a given total spread.*

This turns the problem into searching for the largest total reach S such that some balanced split of S between the left and right directions, respecting how far each direction can actually go, costs no more than the given number of days.

---

## Brute Force Solution

A more roundabout way to solve this is to simulate the entire process day by day, trying every possible choice of which base to order and how many soldiers to move, searching for the strategy that maximizes the final count of fortified bases.

### Step by step algorithm

- Track the exact number of soldiers at every base as the simulation state.
- At every day, try every possible choice of base, direction, and number of soldiers to move.
- After each day's move, add a new soldier to the home base to reflect the automatic spawn.
- Recurse or search through every possible sequence of choices across all m days, tracking the best final count of fortified bases seen.

![Trying every possible sequence of daily orders eventually finds the best outcome, but at overwhelming cost.](../images/cf-1373c-war-strategy/1786229218891-816579294.png)

*Trying every possible sequence of daily orders eventually finds the best outcome, but at overwhelming cost.*

**python**

```python
def brute_force(n, m, k, day_limit):
    from functools import lru_cache

    start = [0] * (n + 1)
    start[k] = 1

    best = [1]

    def simulate(state, days_left):
        fortified = sum(1 for x in state[1:] if x > 0)
        best[0] = max(best[0], fortified)
        if days_left == 0:
            return
        for i in range(1, n + 1):
            if state[i] == 0:
                continue
            for amt in range(0, state[i] + 1):
                for target in (i - 1, i + 1):
                    if 1 <= target <= n:
                        new_state = state[:]
                        new_state[i] -= amt
                        new_state[target] += amt
                        new_state[k] += 1
                        simulate(new_state, days_left - 1)

    simulate(start, min(m, day_limit))
    return best[0]
```

**java**

```java
static int bruteForce(int n, int m, int k, int dayLimit) {
    // Recursively try every base, direction, and amount to move each day,
    // tracking the maximum number of fortified bases seen across every path.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, int k, int dayLimit) {
    // Recursively try every base, direction, and amount to move each day,
    // tracking the maximum number of fortified bases seen across every path.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

### Why the code is written this way

- Every possible order, base, direction, and quantity, is tried at every single day, covering every conceivable strategy.
- The count of fortified bases is checked after every simulated day, since the best outcome could occur before all days are used.
- The spawn at the home base is applied automatically after every simulated move, matching the problem's own timing rules.

### Note

This brute force is only practical for a tiny number of days and bases, since the branching factor at every single day is already large.

---

## Analyze the Brute Force

This method is correct, since it explores every possible sequence of daily decisions. But the number of choices at each day grows with both the number of soldiers present and the number of bases, and m can reach a billion, making this approach utterly infeasible beyond the smallest test cases.

> **Time and Space Complexity**
> 
> Time: exponential in the number of days simulated, completely infeasible for the given constraints.  
> Space: O(n) per simulated state, with an exponential number of states explored.

The brute force wastes enormous effort exploring strategies that never needed to be considered, since the minimum days required to reach any given spread follows a predictable formula once the build-up-then-push structure is understood.

---

## Optimize the Solution

Work out the minimum number of days needed to fortify a bases to the left and b bases to the right simultaneously, then search over possible total reach values to find the largest one achievable within the given number of days, respecting how far each direction can actually extend.

- Compute how far left, dl, and how far right, dr, the home base can possibly reach, based on its position and the number of bases.
- For a candidate total reach S, split it as evenly as possible between the two directions, while respecting the maximum reach on each side.
- Compute the minimum days needed for that split using the formula, total reach plus the larger of the two sides minus 1.
- Search over possible values of S, from 0 up to the maximum possible reach, to find the largest S whose minimum cost does not exceed the given number of days.
- Report the largest such S plus 1, since the home base itself always counts.

---

## Optimized Solution

### Dry run for n = 7, m = 7, k = 4

Here dl and dr are both 3. Trying a total reach of S equal to 5, the most balanced split within the direction limits is 3 on one side and 2 on the other, giving a cost of 5 plus 3 minus 1, which is 7. Since 7 days are available, this split is achievable, giving a final answer of 5 plus 1, which is 6, matching the expected answer. Trying a total reach of 6 would require an even less balanced split, since both directions cap at 3, forcing a cost higher than 7 days, so 5 is indeed the largest achievable total reach.

### Why This Works

Fortifying a bases on one side and b bases on the other side always costs exactly a plus b plus the larger of a and b, minus 1 days, since the smaller side's build-up work can be interleaved with free time while the larger side's frontier is still being extended, and this combined cost only ever increases as the total reach increases. Because of this steady growth, searching over candidate total reach values and checking feasibility with a direct formula reliably finds the largest achievable spread, without ever needing to simulate the actual sequence of daily orders.

![Searching over possible total reach values, always balancing the split, finds the largest spread achievable within the day budget.](../images/cf-1373c-war-strategy/1786229221238-46625815.png)

*Searching over possible total reach values, always balancing the split, finds the largest spread achievable within the day budget.*

### Code walkthrough

**python**

```python
def solve(n, m, k):
    dl = k - 1
    dr = n - k

    def min_cost(S):
        if S == 0:
            return 0
        lo_a = max(0, S - dr)
        hi_a = min(dl, S)
        best_M = None
        for a in (lo_a, hi_a, S // 2, (S + 1) // 2):
            if lo_a <= a <= hi_a:
                b = S - a
                M = max(a, b)
                if best_M is None or M < best_M:
                    best_M = M
        return S + best_M - 1

    lo, hi, best = 0, dl + dr, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        if min_cost(mid) <= m:
            best = mid
            lo = mid + 1
        else:
            hi = mid - 1
    return best + 1
```

**java**

```java
static long minCost(long S, long dl, long dr) {
    if (S == 0) return 0;
    long loA = Math.max(0, S - dr);
    long hiA = Math.min(dl, S);
    long bestM = Long.MAX_VALUE;
    long[] candidates = {loA, hiA, S / 2, (S + 1) / 2};
    for (long a : candidates) {
        if (a >= loA && a <= hiA) {
            long b = S - a;
            long M = Math.max(a, b);
            bestM = Math.min(bestM, M);
        }
    }
    return S + bestM - 1;
}

static long solve(long n, long m, long k) {
    long dl = k - 1, dr = n - k;
    long lo = 0, hi = dl + dr, best = 0;
    while (lo <= hi) {
        long mid = lo + (hi - lo) / 2;
        if (minCost(mid, dl, dr) <= m) { best = mid; lo = mid + 1; }
        else hi = mid - 1;
    }
    return best + 1;
}
```

**cpp**

```cpp
long long minCost(long long S, long long dl, long long dr) {
    if (S == 0) return 0;
    long long loA = max(0LL, S - dr);
    long long hiA = min(dl, S);
    long long bestM = LLONG_MAX;
    long long candidates[4] = {loA, hiA, S / 2, (S + 1) / 2};
    for (long long a : candidates) {
        if (a >= loA && a <= hiA) {
            long long b = S - a;
            long long M = max(a, b);
            bestM = min(bestM, M);
        }
    }
    return S + bestM - 1;
}

long long solve(long long n, long long m, long long k) {
    long long dl = k - 1, dr = n - k;
    long long lo = 0, hi = dl + dr, best = 0;
    while (lo <= hi) {
        long long mid = lo + (hi - lo) / 2;
        if (minCost(mid, dl, dr) <= m) { best = mid; lo = mid + 1; }
        else hi = mid - 1;
    }
    return best + 1;
}
```

---

## Further Optimization (If Possible)

The binary search already runs in a logarithmic number of steps relative to the maximum possible reach, and each step does only constant work computing the balanced split and its cost. Since the answer itself can be as large as n, this logarithmic search is already extremely fast and does not need further optimization.

> **Why There Is Only One Real Rule Here**
> 
> Once the exact cost formula for a balanced split is known, the entire search collapses into a small number of formula evaluations. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every daily choice) | Exponential in the number of days | O(n) per state, exponentially many states | Correct only for tiny inputs, hopelessly slow otherwise. |
| Optimized (binary search over total reach) | O(log n) per test case | O(1) extra | The expected answer, a direct search using a proven cost formula. |

---

## Key Takeaways

The core idea is that fortifying a spread of bases requires a predictable build-up-then-push cost rather than a simple distance count, and this cost grows steadily enough with the total spread that binary searching over the spread size finds the optimal answer directly.

### Common Mistakes

- Assuming the cost to reach a distance is simply equal to that distance, ignoring the extra days needed to keep intermediate bases occupied at the end.
- Treating the two directions as fully independent, adding their individual single-direction costs instead of recognizing the shared efficiency of a balanced split.
- Forgetting to cap the reach on each side by how many bases are actually available in that direction.
- Using linear search instead of binary search over the total reach, missing the fact that feasibility only ever gets harder as the reach grows.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Home base at one end of the line | Only one direction has any reach at all, the other contributes nothing. |
| Extremely large m | The entire line can eventually be fortified, capped at n. |
| m equal to 1 | Only a single hop in one direction is possible, giving at most 2 fortified bases. |
| Home base exactly in the middle | The optimal split tends to stay balanced between both directions. |

### Interview Tips

This problem rewards carefully deriving the true cost of maintaining a spread of occupied positions, rather than assuming a naive distance-based cost. Explaining why a balanced split between two directions is cheaper than an unbalanced one, and why that makes the overall feasibility monotonic in the total reach, demonstrates the exact reasoning needed to justify using binary search here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if soldiers could move more than one step per day, think about how the build-up-then-push cost formula would need to change.  
>   
> If they say can you also report the exact sequence of daily orders achieving the optimal spread, think about reconstructing the staged build-up plan from the chosen balanced split.  
>   
> If they say what if there were multiple home bases spawning soldiers instead of just one, think about how the independent build-up cost per direction might change with multiple supply sources.

### Interview Follow up Questions

- How would you reconstruct the actual sequence of daily orders that achieves the optimal spread?
- What changes if a soldier could move more than one base per day?
- How would the formula change if there were two home bases instead of one, each spawning a new soldier daily?
- Can you prove why balancing the split between the two directions always minimizes the combined cost for a fixed total reach?

### Pattern Connections

- Binary search on the answer problems, where a feasibility check that only gets harder as the target grows allows searching directly for the best achievable value.
- Resource build-up and relay problems, where reaching a distant target while preserving intermediate progress costs more than the raw distance alone.
- Balanced allocation problems, where splitting a fixed total as evenly as possible between two constrained groups minimizes overall cost.

> **Complexity Summary**
> 
> The optimized method runs in O(log n) time per test case, using O(1) extra space beyond the input.

---

## Final Summary

- Pattern: binary search on the answer over a monotonic cost function.
- Core Idea: fortifying a spread of bases costs more than the raw distance due to needing to keep intermediate bases occupied, and a balanced split between both directions minimizes this extra cost for a given total spread.
- Time: O(log n) for the optimized method. Exponential for the brute force day by day simulation.
- Space: O(1) extra for the optimized method.
- Most Important Observation: the combined cost of reaching a on one side and b on the other is a plus b plus the larger of a and b, minus 1, which grows steadily enough with the total reach to support binary search.
- Interview Difficulty: hard, a strong example of deriving a precise cost formula before applying binary search on the answer.
- One line memory trick: balance the spread between both directions, and search for the largest total reach the day budget allows.

---

# Practice in the code editor

## Problem

You are a military commander deploying troops across n bases standing in a line and numbered from 1 to n. Base k is your headquarters. Initially there is exactly one soldier, stationed at base k, and all other bases are empty.

The campaign lasts m days. Each day happens in this order:
- You issue one command: choose a base i and move any number of the soldiers currently at base i (from 0 to all of them) together, either all to base i - 1 or all to base i + 1. Soldiers cannot move beyond base 1 or base n.
- Then one new soldier arrives at base k. This new soldier cannot move on the day he arrives.

A base is fortified if it holds at least one soldier. After the m-th day, what is the maximum possible number of fortified bases?

Notes:
- Only one base can send soldiers per day, and they all move one step in the same direction.
- The fortified bases in an optimal plan always form one contiguous block that contains base k.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains three integers n, m and k.

Output format:
For each test case print a single line with the maximum number of fortified bases after m days.

## Examples

**Example 1**

```
Input:  t = 7, cases: (n = 3, m = 1, k = 3), (3, 3, 2), (4, 2, 2), (3, 2, 1), (4, 3, 3), (7, 7, 4), (100000, 1000000000, 100000)
Output: 2
3
3
2
3
6
100000
```

Case 1: on day 1 move the soldier from base 3 to base 2, then a new soldier arrives at base 3, so bases 2 and 3 are fortified. Case 3: day 1 move the soldier to base 1, a new one arrives at base 2; day 2 move that soldier to base 3, another arrives at base 2; bases 1, 2, 3 are fortified. Case 4: after 2 days the soldier sent toward base 3 would leave base 2 empty, so only 2 bases can be held. In the last case there are enough days to fill every base.
**Example 2**

```
Input:  t = 1, cases: (n = 1, m = 1, k = 1)
Output: 1
```

There is only one base and it always holds a soldier, so the answer is 1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= k <= n <= 10^5`
- `1 <= m <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Reaching a distance b in one direction while keeping every base up to that distance occupied costs 2b - 1 days, not just b days.

</details>

<details><summary>Hint 2</summary>

Splitting the total reach between both directions as evenly as possible minimizes the combined cost for a fixed total.

</details>

<details><summary>Hint 3</summary>

The combined cost of reaching a on one side and b on the other is a + b + max(a, b) - 1, which only grows as the total reach grows, supporting binary search.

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
        long long n, m, k;
        cin >> n >> m >> k;

        // Write your solution here.
        // Binary search over total reach S, balancing the split between dl and dr.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            long n = Long.parseLong(st.nextToken());
            long m = Long.parseLong(st.nextToken());
            long k = Long.parseLong(st.nextToken());

            // Write your solution here.
            // Binary search over total reach S, balancing the split between dl and dr.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, m, k = map(int, input().split())

        # Write your solution here.
        # Binary search over total reach S, balancing the split between dl and dr.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, m, k] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Binary search over total reach S, balancing the split between dl and dr.
}

```

## Sample test cases

**Test 1**

Input:

```
7
3 1 3
3 3 2
4 2 2
3 2 1
4 3 3
7 7 4
100000 1000000000 100000
```

Expected output:

```
2
3
3
2
3
6
100000
```

