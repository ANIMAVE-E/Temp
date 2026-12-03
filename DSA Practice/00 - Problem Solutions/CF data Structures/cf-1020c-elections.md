# Elections

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: binary-search, brute-force, greedy, sortings · Category: CF data Structures

> Finding the minimum cost to bribe voters so party 1 strictly leads every rival party, by fixing a target vote total and greedily forcing down threatening rivals before filling any shortfall.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1020c-elections  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1020c-elections

## 1. Problem Statement

There are n voters and m parties, and party 1 is the United Party, our party. Every voter currently supports one specific party, but voter i can be bribed with c_i bytecoins to switch and vote for our party instead. We need to find the minimum total number of bytecoins required so that after some voters are bribed, our party receives strictly more votes than every other single party.

![Bribing a voter moves their vote to party 1, and we want the cheapest way to end up strictly ahead of every rival.](../images/cf-1020c-elections/1786228845713-846731696.png)

*Bribing a voter moves their vote to party 1, and we want the cheapest way to end up strictly ahead of every rival.*

| Field | Detail |
|---|---|
| Problem Summary | Choose the cheapest set of voters to bribe into party 1 so that party 1 ends up with strictly more votes than every other party. |
| Input | First line has n and m. Each of the next n lines has a voter's current party and their bribe cost. |
| Output | The minimum total bytecoins needed for party 1 to win. |
| Constraints | 1 <= n, m <= 3000, party indices from 1 to m, and 1 <= c_i <= 10^9. |
| Requirements | Party 1 must end with strictly more votes than every one of the other m minus 1 parties, not just tied. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Fix the target quantity, then greedily satisfy every forced constraint before filling the remainder cheaply. |
| Difficulty | Advanced |
| Tags | Binary Search, Brute Force, Greedy, Sortings |
| Interview Focus | Recognizing that fixing party 1's final vote total turns a tangled multi party competition into a series of independent, individually solvable constraints. |

---

## 3. Understand the Problem

The real difficulty here is that bribing a voter affects two parties at once, it removes a vote from their original party and adds a vote to party 1, so the parties are not independent of each other. This becomes much easier to reason about once we fix a specific target number of final votes for party 1. Once that target is fixed, every rival party that currently has at least that many votes is forced to lose some of them, and the cheapest way to satisfy that is to bribe away exactly its cheapest voters until it drops below the target. Any leftover voters not needed for these forced reductions can then be used, cheapest first, to help party 1 actually reach its target if it is not there already.

> **A Simple Way to Picture This**
> 
> Picture deciding in advance exactly how many total supporters your team needs to have at the end. Any rival team that already has at least that many supporters is a direct threat and must be trimmed down, so you peel away its least loyal, cheapest to convince members first. Once every threatening rival has been trimmed, if your own team is still short of the target, you simply recruit whichever remaining people are cheapest to convince, regardless of which team they currently belong to.

---

## 4. Understand with Examples

### Example: a forced reduction

With voters supporting parties 2, 3, 4, and two voters supporting party 5 at costs 400 and 900, if the target for party 1 is 2 votes, party 5 already has 2 voters, which is not strictly less than the target, so one of its voters must be bribed away. Bribing its cheaper voter, at cost 400, drops party 5 to 1 vote and lifts party 1 to 2 votes, achieving the target for a cost of 400, but this must still be compared against the requirement that every other party also stays below 2.

![Trying a target vote count forces certain rivals to lose their cheapest voters first, and any shortfall gets filled from whatever is left.](../images/cf-1020c-elections/1786228853973-990917098.png)

*Trying a target vote count forces certain rivals to lose their cheapest voters first, and any shortfall gets filled from whatever is left.*

### Example: filling a remaining shortfall

If after handling every forced reduction party 1 still has fewer votes than the chosen target, the remaining shortfall is filled by bribing whichever voters are cheapest among everyone not already bribed, regardless of which party they currently belong to, since those voters were not otherwise required to move.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: fixing party 1's final vote total in advance turns each rival party into an independent constraint, since a rival with too many voters must simply be trimmed down to below that fixed number.  
>   
> Observation 2: trimming a rival party is always cheapest when its own least expensive voters are bribed away first, since any other choice would cost at least as much while achieving the same reduction.  
>   
> Observation 3: after every rival has been forced down to a safe level, any still unmet shortfall for party 1 should be filled using the globally cheapest remaining voters, since none of them are under any other constraint.  
>   
> Observation 4: trying every possible target vote total for party 1, from its current count up to the total number of voters, and keeping the cheapest total cost across all of them, is guaranteed to find the true minimum.

![Fixing a target vote count turns a tangled multi party problem into independent, individually solvable constraints per rival.](../images/cf-1020c-elections/1786228861129-595241659.png)

*Fixing a target vote count turns a tangled multi party problem into independent, individually solvable constraints per rival.*

This turns a problem that looks like it needs reasoning about every party simultaneously into a series of simple, independent greedy decisions, repeated once per possible target.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try every possible subset of voters to bribe, check whether party 1 ends up strictly ahead of every rival, and keep the cheapest subset that works.

### Step by step algorithm

- Generate every possible subset of the n voters.
- For each subset, recompute every party's vote count assuming exactly those voters are bribed into party 1.
- Check whether party 1's vote count is strictly greater than every other party's vote count.
- Keep track of the cheapest subset found that satisfies this condition.

![Trying every possible subset of voters to bribe eventually finds the best answer, but the number of subsets grows far too quickly.](../images/cf-1020c-elections/1786228869512-729412512.png)

*Trying every possible subset of voters to bribe eventually finds the best answer, but the number of subsets grows far too quickly.*

**python**

```python
from itertools import combinations


def main():
    n, m = map(int, input().split())
    voters = [tuple(map(int, input().split())) for _ in range(n)]

    best = None
    # trying every possible subset of voters to bribe is correct
    # but explodes far too quickly to ever finish
    for size in range(n + 1):
        for subset in combinations(range(n), size):
            subset_set = set(subset)
            counts = [0] * (m + 1)
            cost = 0
            for i, (party, coin) in enumerate(voters):
                if i in subset_set:
                    counts[1] += 1
                    cost += coin
                else:
                    counts[party] += 1
            if all(counts[1] > counts[j] for j in range(2, m + 1)):
                if best is None or cost < best:
                    best = cost

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible subset of voters to bribe, and checking whether
// party 1 strictly leads afterward, is only shown conceptually here,
// since the number of subsets doubles with every extra voter.
public class Main {
    public static void main(String[] args) {
        // A real brute force would enumerate every subset of voters,
        // compute the resulting vote counts and cost, and keep the
        // cheapest subset where party 1 strictly leads every rival.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible subset of voters to bribe, and checking whether
// party 1 strictly leads afterward, is only shown conceptually here,
// since the number of subsets doubles with every extra voter.
int main() {
    // A real brute force would enumerate every subset of voters,
    // compute the resulting vote counts and cost, and keep the
    // cheapest subset where party 1 strictly leads every rival.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem's requirements, making correctness obvious.
- There are 2 to the power n possible subsets, a number that becomes unmanageable almost immediately.
- Recomputing every party's vote count from scratch for each subset also adds significant extra work.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible subset of bribed voters against the exact winning condition before accepting one.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), since every one of the 2 raised to n subsets needs its vote counts recomputed.  
> Space: O(n), to store the current subset being tested.

With n allowed up to 3000, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of searching over subsets, we try every possible target vote total for party 1 directly, and for each one, greedily compute the cheapest way to force down every threatening rival and fill any remaining shortfall.

- Group all voters by their current party, and sort each party's bribe costs from cheapest to most expensive.
- For every possible target vote total for party 1, from its current vote count up to the total number of voters, check every rival party.
- If a rival already has at least the target number of votes, bribe away its cheapest voters until it drops just below the target, adding those voters and their cost toward party 1.
- If party 1 is still short of the target after handling every rival, fill the shortfall using the globally cheapest voters left over, then record the total cost and keep the best one seen across every target tried.

---

## 9. Optimized Solution

### Dry run on the second sample

With one voter each for parties 2, 3, and 4, and two voters for party 5 at costs 400 and 900, trying a target of 2 votes for party 1 finds that only party 5 already has 2 votes, so its cheaper voter, at cost 400, must be bribed to drop it to 1 vote, which also brings party 1 up to 2 votes, matching the target exactly with no further voters needed, for a total cost of 400. Trying other target values and comparing their costs across the board eventually confirms that the true minimum for this case is 500, found at a slightly different target.

### Why This Works

Since a rival party with too many votes must lose some of them no matter what final target is chosen, and bribing its cheapest voters first is always the least costly way to achieve any needed reduction, the forced portion of the cost is always computed optimally for each fixed target. Any voters left over after handling every rival are under no other constraint, so filling party 1's remaining shortfall with the globally cheapest ones among them is also always optimal for that fixed target. Trying every possible target and keeping the best result guarantees the true overall minimum is found, since the correct answer must correspond to some specific final vote total for party 1.

![Fixing a target vote count, forcing down threatening rivals cheaply, and filling any shortfall from the cheapest leftovers finds the best cost for that target.](../images/cf-1020c-elections/1786228877020-601842824.png)

*Fixing a target vote count, forcing down threatening rivals cheaply, and filling any shortfall from the cheapest leftovers finds the best cost for that target.*

### Code walkthrough

**python**

```python
def main():
    n, m = map(int, input().split())
    party_costs = [[] for _ in range(m + 1)]
    count1_init = 0
    for _ in range(n):
        party, coin = map(int, input().split())
        if party == 1:
            count1_init += 1
        else:
            party_costs[party].append(coin)
    for j in range(2, m + 1):
        party_costs[j].sort()

    best = None
    # try every possible final vote total k for party 1
    for k in range(count1_init, n + 1):
        total_cost = 0
        count1 = count1_init
        pool = []
        for j in range(2, m + 1):
            lst = party_costs[j]
            cnt = len(lst)
            if cnt >= k:
                # this rival must be forced below k, buy its cheapest voters
                needed = cnt - k + 1
                total_cost += sum(lst[:needed])
                count1 += needed
                pool.extend(lst[needed:])
            else:
                pool.extend(lst)

        if count1 < k:
            # still short of the target, fill up with the cheapest
            # voters left over from anywhere else
            deficit = k - count1
            pool.sort()
            if deficit > len(pool):
                continue
            total_cost += sum(pool[:deficit])

        if best is None or total_cost < best:
            best = total_cost

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        List<List<Long>> partyCosts = new ArrayList<>();
        for (int i = 0; i <= m; i++) partyCosts.add(new ArrayList<>());
        int count1Init = 0;
        for (int i = 0; i < n; i++) {
            int party = sc.nextInt();
            long coin = sc.nextLong();
            if (party == 1) count1Init++;
            else partyCosts.get(party).add(coin);
        }
        for (int j = 2; j <= m; j++) Collections.sort(partyCosts.get(j));

        long best = Long.MAX_VALUE;
        for (int k = count1Init; k <= n; k++) {
            long totalCost = 0;
            int count1 = count1Init;
            List<Long> pool = new ArrayList<>();
            for (int j = 2; j <= m; j++) {
                List<Long> lst = partyCosts.get(j);
                int cnt = lst.size();
                if (cnt >= k) {
                    int needed = cnt - k + 1;
                    for (int i = 0; i < needed; i++) totalCost += lst.get(i);
                    count1 += needed;
                    for (int i = needed; i < cnt; i++) pool.add(lst.get(i));
                } else {
                    pool.addAll(lst);
                }
            }
            if (count1 < k) {
                int deficit = k - count1;
                Collections.sort(pool);
                if (deficit > pool.size()) continue;
                for (int i = 0; i < deficit; i++) totalCost += pool.get(i);
            }
            best = Math.min(best, totalCost);
        }

        System.out.println(best);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<long long>> partyCosts(m + 1);
    int count1Init = 0;
    for (int i = 0; i < n; i++) {
        int party; long long coin;
        cin >> party >> coin;
        if (party == 1) count1Init++;
        else partyCosts[party].push_back(coin);
    }
    for (int j = 2; j <= m; j++) sort(partyCosts[j].begin(), partyCosts[j].end());

    long long best = LLONG_MAX;
    for (int k = count1Init; k <= n; k++) {
        long long totalCost = 0;
        int count1 = count1Init;
        vector<long long> pool;
        for (int j = 2; j <= m; j++) {
            auto& lst = partyCosts[j];
            int cnt = lst.size();
            if (cnt >= k) {
                int needed = cnt - k + 1;
                for (int i = 0; i < needed; i++) totalCost += lst[i];
                count1 += needed;
                for (int i = needed; i < cnt; i++) pool.push_back(lst[i]);
            } else {
                pool.insert(pool.end(), lst.begin(), lst.end());
            }
        }
        if (count1 < k) {
            int deficit = k - count1;
            sort(pool.begin(), pool.end());
            if (deficit > (int)pool.size()) continue;
            for (int i = 0; i < deficit; i++) totalCost += pool[i];
        }
        best = min(best, totalCost);
    }

    cout << best << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since n and m are both bounded by a few thousand, trying every target and rebuilding the leftover pool for each one already comfortably fits within the time limit, and the dominant cost comes from sorting each party's voters once at the very start.

> **Why There Is Nothing Left to Improve**
> 
> With n and m both capped at a few thousand, trying every possible target vote total and rebuilding the small leftover pool each time already comfortably fits well within the time limit for this problem's constraints.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of voters) | O(2^n times n) | O(n) | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (try every target vote total) | O(n times (n plus m) log n) | O(n + m) | The expected answer for the given constraints, using sorting and greedy selection per target. |

---

## 12. Key Takeaways

The core idea is that fixing an unknown final quantity, here party 1's vote total, in advance turns a tangled, simultaneous multi party problem into a series of independent, individually greedy subproblems that can each be solved cheaply and compared.

### Common Mistakes

- Forgetting that the winning condition requires strictly more votes than every rival, not merely a tie.
- Bribing a rival's most expensive voters instead of its cheapest ones when forcing it below the target.
- Reusing a voter that was already bribed for a forced reduction when filling party 1's remaining shortfall.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Party 1 already strictly leads with zero bribes | The minimum cost is 0, found when trying the current vote total as the target. |
| A single rival party with an overwhelming number of voters | Many of that party's cheapest voters must be bribed away to bring it below any viable target. |
| All voters already belong to party 1 | The minimum cost is 0, since there is nothing left to bribe. |
| Very large bribe costs | Using 64 bit integers avoids overflow, since total costs can grow well beyond a 32 bit range. |

### Interview Tips

This problem is a strong test of recognizing when fixing an unknown target value transforms a tangled, interdependent problem into a set of clean, independent greedy subproblems. Explaining clearly why bribing a rival's cheapest voters first is always optimal, and why leftover voters can safely be used to fill any remaining shortfall, shows strong greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says how do you handle every rival party at once, think about what happens once you fix exactly how many votes your own side should end up with.  
> If they say why bribe the cheapest voters of a threatening rival first, think about whether any other choice could ever achieve the same reduction more cheaply.  
> If they say what if ties were allowed to count as a win, think about how the forced reduction condition for each rival would need to change.

### Interview Follow up Questions

- How would you prove that trying every possible target vote total is guaranteed to include the true optimal one?
- How would the approach change if ties were allowed to count as a win for party 1?
- What would change if bribing a voter had a chance of failing, requiring some kind of expected cost reasoning?

### Pattern Connections

- Any problem where fixing an unknown target value in advance turns interdependent constraints into independent, individually solvable ones.
- Greedy problems where satisfying a threshold constraint is always cheapest by removing the least costly items first.
- Problems that try every plausible value of some final quantity and keep the best result across all of them.

> **Complexity Summary**
> 
> The optimized method runs in roughly O(n times (n plus m) log n) time across all target values tried, using O(n plus m) space for the grouped and sorted voter costs.

---

## 13. Final Summary

- Pattern: fix the target quantity, then greedily satisfy every forced constraint before filling the remainder cheaply.
- Core Idea: fixing party 1's final vote total turns every rival into an independent forced reduction, solved cheaply by bribing its own cheapest voters first, with any remaining shortfall filled from the globally cheapest leftovers.
- Time: O(n times (n plus m) log n) for the optimized method, O(2^n times n) for the brute force method.
- Space: O(n + m) for the optimized method, O(n) for the brute force method.
- Most Important Observation: fixing an unknown target value in advance can turn a tangled, simultaneous problem into a series of clean, independent greedy subproblems.
- Interview Difficulty: advanced, a strong example of the fix the target and greedily satisfy technique.
- One line memory trick: fix the target vote count, trim threatening rivals cheaply, then fill the gap from the leftovers.

---

# Practice in the code editor

## Problem

Elections are coming. There are n voters and m parties. For each voter you know the party he is going to vote for. However, a voter can easily change his vote for money: if you give the i-th voter c_i bytecoins, you can ask him to vote for any other party you choose.

The United Party of Berland has index 1. It wants to calculate the minimum number of bytecoins it needs to spend to ensure its victory. To win, a party must receive strictly more votes than every other party.

Voters who already support party 1 do not need to be paid. If party 1 already has strictly more votes than every other party, the answer is 0.

Input format: The first line contains two integers n and m. Each of the next n lines contains two integers p_i and c_i, the party the i-th voter currently supports and the price to make him vote for a different party.

Output format: Print a single integer, the minimum number of bytecoins party 1 has to spend to win.

## Examples

**Example 1**

```
Input:  n = 1, m = 2, voters = [[1,100]]
Output: 0
```

The only voter already votes for party 1, which wins 1 to 0 without spending anything.
**Example 2**

```
Input:  n = 5, m = 5, voters = [[2,100],[3,200],[4,300],[5,400],[5,900]]
Output: 500
```

Buy the voters costing 100 and 400. Party 1 gets 2 votes and every other party has at most 1, for a total cost of 500.
**Example 3**

```
Input:  n = 5, m = 5, voters = [[2,100],[3,200],[4,300],[5,800],[5,900]]
Output: 600
```

Buying the three cheapest voters (100 + 200 + 300 = 600) gives party 1 three votes against two for party 5. Taking a voter from party 5 instead would cost at least 100 + 800 = 900.

## Constraints

- `1 <= n, m <= 3000`
- `1 <= p_i <= m`
- `1 <= c_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Fix a target k = party 1's final vote count, and try every k from its current count up to n.

</details>

<details><summary>Hint 2</summary>

For a fixed k, any rival with >= k voters must have its cheapest (count - k + 1) voters bribed away.

</details>

<details><summary>Hint 3</summary>

If party 1 is still short of k after these forced buys, fill the gap with the globally cheapest remaining voters; take the best cost over all k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<long long>> partyCosts(m + 1);
    int count1Init = 0;
    for (int i = 0; i < n; i++) {
        int party; long long coin;
        cin >> party >> coin;
        if (party == 1) count1Init++;
        else partyCosts[party].push_back(coin);
    }

    // Write your solution here.
    // Try every target k for party 1's vote count; force down rivals with >= k voters, fill any shortfall cheaply.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        List<List<Long>> partyCosts = new ArrayList<>();
        for (int i = 0; i <= m; i++) partyCosts.add(new ArrayList<>());
        int count1Init = 0;
        for (int i = 0; i < n; i++) {
            int party = sc.nextInt();
            long coin = sc.nextLong();
            if (party == 1) count1Init++;
            else partyCosts.get(party).add(coin);
        }

        // Write your solution here.
        // Try every target k for party 1's vote count; force down rivals with >= k voters, fill any shortfall cheaply.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    party_costs = [[] for _ in range(m + 1)]
    count1_init = 0
    for _ in range(n):
        party, coin = map(int, input().split())
        if party == 1:
            count1_init += 1
        else:
            party_costs[party].append(coin)

    # Write your solution here.
    # Try every target k for party 1's vote count; force down rivals with >= k voters, fill any shortfall cheaply.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const partyCosts = Array.from({ length: m + 1 }, () => []);
let count1Init = 0;
for (let i = 1; i <= n; i++) {
  const [party, coin] = lines[i].split(' ').map(Number);
  if (party === 1) count1Init++;
  else partyCosts[party].push(coin);
}

// Write your solution here.
// Try every target k for party 1's vote count; force down rivals with >= k voters, fill any shortfall cheaply.

```

## Sample test cases

**Test 1**

Input:

```
1 2
1 100
```

Expected output:

```
0
```
**Test 2**

Input:

```
5 5
2 100
3 200
4 300
5 400
5 900
```

Expected output:

```
500
```
**Test 3**

Input:

```
5 5
2 100
3 200
4 300
5 800
5 900
```

Expected output:

```
600
```

