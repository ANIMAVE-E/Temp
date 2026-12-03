# Round Dances

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: dsu, union-find, graph-structure · Category: Dsu Union Find

> Given each person's single remembered neighbor, find the minimum and maximum possible number of round dances, using union find to group people and classify each group as a fully locked closed loop or a flexible open chain.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1833e-round-dances  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1833e-round-dances

## Problem Statement

A group of people danced several round dances, where every dance has at least 2 people, and every person has exactly 2 neighbors in their own dance, though a 2 person dance uses the same single neighbor on both sides. Each person only remembers 1 of their 2 neighbors. Given everyone's single remembered neighbor, determine the minimum and the maximum possible number of round dances that could have actually happened.

![Each remembered neighbor confirms 1 real connection, but every person's second connection remains flexible unless another person's report happens to confirm it too.](../images/cf-1833e-round-dances/1786303076516-544885845.png)

*Each remembered neighbor confirms 1 real connection, but every person's second connection remains flexible unless another person's report happens to confirm it too.*

| Field | Detail |
|---|---|
| Problem Summary | Given each person's 1 remembered neighbor, find the minimum and maximum number of round dances consistent with this information. |
| Input | The number of people, followed by each person's single remembered neighbor. |
| Output | 2 integers, the minimum and maximum possible number of round dances. |
| Constraints | n up to 200000, with the total across all test cases also bounded by 200000, and the input always guaranteed valid. |
| Requirements | Every round dance must have at least 2 people, with each person having exactly 2 neighbors within it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping people through their remembered edges into connected components, then classifying each component by whether every vertex already has both neighbors confirmed, or only 1. |
| Difficulty | Intermediate |
| Tags | DSU, Union-Find, Graph Structure |
| Interview Focus | Recognizing that every remembered edge always confirms 1 real connection, that a component with every vertex fully confirmed represents 1 completely locked dance, and that a component with 2 loose ends can either close on its own or merge freely with other loose components. |

---

## Understand the Problem

Every person's remembered neighbor always corresponds to a genuine real connection in whatever dance they belonged to, so collecting every remembered edge into a single graph reveals a set of confirmed connections. Since each person has only 2 real neighbors total, every person in this confirmed graph has a degree of either 1, meaning only 1 of their 2 neighbors is currently known, or 2, meaning both of their neighbors are already fully determined. A connected group where every person already has both neighbors confirmed represents a dance that is completely locked in place, with no remaining freedom at all. A connected group where exactly 2 people still have an unconfirmed second neighbor represents an open chain, which can either close upon itself to form its own separate dance, or link up with other open chains to form 1 larger combined dance instead.

> **A Simple Way to Picture This**
> 
> Picture several short chains of people holding hands on only 1 side, plus some fully closed rings of people already holding hands on both sides. The closed rings can never change, but the open chains can either hook their own 2 loose ends together to form a small ring, or connect their loose ends to other open chains to form 1 much bigger combined ring instead.

---

## Understand with Examples

### Example: remembered neighbors [2, 1, 4, 3, 6, 5] for 6 people

Person 1 remembers person 2, and person 2 remembers person 1, confirming a single connection between them, with both people still needing exactly 1 more neighbor each. The same pattern repeats for persons 3 and 4, and again for persons 5 and 6, giving 3 separate open chains, each made of exactly 2 people. All 3 open chains can link together end to end into 1 single giant ring of all 6 people, giving a minimum of 1 dance, or each open chain can instead close upon itself using the same partner on both sides, giving a maximum of 3 separate small dances.

![3 separate open chains of 2 people each can either merge into 1 giant ring or close individually into 3 small separate rings.](../images/cf-1833e-round-dances/1786303078536-845120435.png)

*3 separate open chains of 2 people each can either merge into 1 giant ring or close individually into 3 small separate rings.*

### Example: remembered neighbors [2, 3, 1, 5, 6, 4] for 6 people

Person 1 remembers person 2, person 2 remembers person 3, and person 3 remembers person 1, forming a fully closed triangle where every person already has both their neighbors confirmed. The same pattern repeats separately for persons 4, 5, and 6. Since both of these groups are already completely locked closed rings with no remaining freedom, the answer is fixed at exactly 2 dances for both the minimum and the maximum.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: collecting every remembered edge into a single graph always shows every person with either exactly 1 or exactly 2 confirmed neighbors, since nobody can ever have more than their true 2 real neighbors.  
>   
> Observation 2: a connected group in this graph where every person already has both neighbors confirmed forms a fully closed loop, contributing exactly 1 fixed dance with zero remaining flexibility.  
>   
> Observation 3: a connected group where exactly 2 people still need 1 more neighbor forms an open chain, which always has exactly 2 loose ends, ready to be linked further.  
>   
> Observation 4: for the maximum, every open chain should close upon its own 2 loose ends separately, while for the minimum, every open chain should link together into 1 single giant combined ring instead.

![Classifying every connected group as either a fully locked closed loop or an open chain with 2 loose ends directly determines both the minimum and maximum answer.](../images/cf-1833e-round-dances/1786303080210-938016259.png)

*Classifying every connected group as either a fully locked closed loop or an open chain with 2 loose ends directly determines both the minimum and maximum answer.*

This turns the whole problem into a union find grouping pass, followed by classifying every group as either a locked loop or an open chain, then combining these counts using simple addition rules for the minimum and maximum.

---

## Brute Force Solution

A more roundabout way to solve this is to explicitly try constructing every possible valid completion of the dance structure by hand, exploring different ways of connecting the open chains together, and tracking the smallest and largest dance counts found across every explored possibility.

### Step by step algorithm

- Build the confirmed connection graph from every remembered edge and find its connected groups.
- For every group, determine whether every member already has both neighbors confirmed, or whether exactly 2 members still need 1 more neighbor.
- Explicitly try every possible way of connecting the open chains to each other, or closing them individually, recomputing the total dance count for each attempted arrangement.
- Track the smallest and largest dance count seen across every explored arrangement.

![Explicitly trying every possible way to connect open chains together works correctly but explores far more possibilities than actually necessary.](../images/cf-1833e-round-dances/1786303081824-71269168.png)

*Explicitly trying every possible way to connect open chains together works correctly but explores far more possibilities than actually necessary.*

**python**

```python
def brute_force(n, a):
    # Explicitly try every combination of merging or closing open
    # chains, tracking the smallest and largest resulting dance count.
    # This becomes extremely slow as the number of open chains grows,
    # since the number of ways to arrange them grows combinatorially.
    pass
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Explicitly try every combination of merging or closing open
    // chains, tracking the smallest and largest resulting dance count.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return new int[]{0, 0};
}
```

**cpp**

```cpp
pair<int,int> bruteForce(int n, vector<int>& a) {
    // Explicitly try every combination of merging or closing open
    // chains, tracking the smallest and largest resulting dance count.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return {0, 0};
}
```

### Why the code is written this way

- Every possible way of connecting or closing the open chains is explicitly considered, one arrangement at a time.
- The total dance count for each arrangement is recomputed to check whether it beats the current best minimum or maximum.
- This approach becomes impractical extremely quickly as the number of open chains increases.

---

## Analyze the Brute Force

This method is correct in principle, but the number of distinct ways to arrange multiple open chains grows combinatorially, making it entirely impractical beyond a tiny handful of chains, since there is no efficient way to enumerate every possible linking arrangement directly.

> **Time and Space Complexity**
> 
> Time: grows combinatorially with the number of open chains, entirely impractical for large inputs.  
> Space: depends heavily on how arrangements are tracked and compared.

The core insight that makes this problem tractable is recognizing that only 2 simple extremes ever matter, either merging every open chain into 1 single giant ring, or closing every open chain individually, without ever needing to explore any arrangement in between.

---

## Optimize the Solution

Use a union find structure to group people through their remembered edges, then classify every resulting group as either a fully locked closed loop or an open chain, and directly compute the minimum and maximum dance counts from these classification totals.

- Initialize a union find structure with 1 node per person, and union every person with their remembered neighbor.
- For every person, track how many distinct neighbors have been confirmed for them so far, either through their own report or through someone else's report naming them.
- For every connected group, check whether every member has exactly 2 confirmed neighbors, marking it as a locked loop, or otherwise mark it as an open chain.
- The maximum is the total number of groups, and the minimum is the number of locked loops plus exactly 1 if any open chains exist at all.

---

## Optimized Solution

### Dry run for remembered neighbors [2, 1, 4, 3, 6, 5]

Unioning every remembered edge gives 3 separate groups, 1 for persons 1 and 2, 1 for persons 3 and 4, and 1 for persons 5 and 6. Checking confirmed neighbor counts shows every person in these 3 groups still has only 1 confirmed neighbor each, so all 3 groups are classified as open chains, with 0 locked loops. The maximum is the total group count of 3, and the minimum is 0 locked loops plus 1 for the presence of open chains, giving exactly 1, matching the expected answer of 1 and 3.

### Why This Works

Since union find correctly and efficiently groups people into their true connected components regardless of processing order, and a component where every member already has 2 confirmed neighbors has absolutely no remaining freedom, such a component always contributes exactly 1 fixed dance. Meanwhile, every open chain component always has exactly 2 loose ends, letting it either close individually to maximize the total dance count, or link together with every other open chain into 1 single combined ring to minimize the total dance count, since any partial merging in between always produces a count strictly between these 2 extremes.

![Classifying every group as a locked loop or an open chain, then applying simple counting rules, directly computes both the minimum and maximum answer.](../images/cf-1833e-round-dances/1786303083410-576084074.png)

*Classifying every group as a locked loop or an open chain, then applying simple counting rules, directly computes both the minimum and maximum answer.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, a):
    dsu = DSU(n)
    confirmed = [set() for _ in range(n + 1)]
    for i in range(1, n + 1):
        dsu.union(i, a[i])
        confirmed[i].add(a[i])
        confirmed[a[i]].add(i)

    from collections import defaultdict
    groups = defaultdict(list)
    for i in range(1, n + 1):
        groups[dsu.find(i)].append(i)

    locked = 0
    open_chains = 0
    for members in groups.values():
        if all(len(confirmed[v]) == 2 for v in members):
            locked += 1
        else:
            open_chains += 1

    minimum = locked + (1 if open_chains > 0 else 0)
    maximum = locked + open_chains
    return minimum, maximum
```

**java**

```java
static int[] solve(int n, int[] a) {
    // Union every remembered edge, track confirmed neighbor counts
    // per person, classify every group as locked or open, then
    // combine these totals into the minimum and maximum.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[]{0, 0};
}
```

**cpp**

```cpp
pair<int,int> solve(int n, vector<int>& a) {
    // Union every remembered edge, track confirmed neighbor counts
    // per person, classify every group as locked or open, then
    // combine these totals into the minimum and maximum.
    // Omitted here for brevity, mirrors the logic described above.
    return {0, 0};
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and every person contributes exactly 1 union operation and a constant amount of confirmed neighbor tracking, this approach already runs in essentially linear time relative to n, matching the theoretical lower bound since every person's report must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every group is correctly classified as either fully locked or open, combining the locked count and open chain count into the final minimum and maximum is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explicit arrangement search) | Combinatorial, impractical for large inputs | Depends on arrangement tracking | Correct in principle but entirely infeasible beyond tiny inputs. |
| Optimized (union find with group classification) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly demonstrating union find combined with degree classification. |

---

## Key Takeaways

The core idea is that every remembered edge confirms exactly 1 real connection, and grouping people through union find reveals components that are either fully locked closed loops with no freedom at all, or open chains with exactly 2 loose ends that can either close individually or merge together, directly giving the maximum and minimum dance counts.

### Common Mistakes

- Assuming the raw union find grouping alone always represents 1 complete dance, without checking whether every member is actually fully locked with both neighbors confirmed.
- Forgetting that a locked closed loop group contributes exactly 1 fixed dance no matter what, unaffected by however the open chains get arranged.
- Incorrectly assuming open chains could split into more than the total number of open chain groups, when the true maximum is simply closing every open chain individually.
- Forgetting the special edge case where there are 0 open chains at all, in which case the minimum and maximum are always exactly equal to the number of locked loops.

### Edge Cases

| Case | Detail |
|---|---|
| Every person's remembered edge forms mutual pairs only | Every group is an open chain of exactly 2 people, maximizing flexibility between merging and closing individually. |
| Every group is already a fully locked closed loop | The minimum and maximum are always exactly equal, with zero remaining freedom anywhere. |
| A mix of both locked loops and open chains | The locked loops always contribute their fixed count, while the open chains contribute either 1 combined dance or their individual count. |
| Exactly 1 single open chain and no locked loops at all | The minimum and maximum are both exactly 1, since there is nothing else to merge with or split from. |

### Interview Tips

This problem rewards carefully distinguishing between vertices with only 1 confirmed neighbor versus vertices with both neighbors already confirmed, since this distinction alone determines the true amount of remaining structural freedom. Clearly explaining why only the 2 extremes, complete merging or complete individual closing, ever need to be considered for the minimum and maximum, rather than exploring every possible partial arrangement, demonstrates strong problem simplification skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to count dances of some specific exact size, think about how partial merging combinations would then genuinely matter, requiring a very different counting approach.  
>   
> If they say can you construct 1 actual valid arrangement achieving the minimum or maximum, think about explicitly chaining every open chain's loose ends together in sequence for the minimum, or closing each one individually for the maximum.  
>   
> If they say what if a person could remember 0 or more than 1 neighbor, think about how the degree classification logic would need to be entirely reworked to handle a variable number of confirmed connections per person.

### Interview Follow up Questions

- How would you explicitly construct 1 valid arrangement that actually achieves the minimum, or the maximum, number of dances?
- What if you needed to count how many valid arrangements produce dances of some specific exact size?
- Can you explain why no arrangement between the 2 extremes ever needs to be separately considered here?
- How would this problem change if a person could remember more than just 1 neighbor?

### Pattern Connections

- Union find connected components problems, where grouping elements reveals important structural properties beyond simple connectivity alone.
- Path and cycle decomposition in graphs with bounded degree, a recurring structural pattern in many graph theory problems.
- Extremal counting problems generally, where only the 2 boundary extremes need to be directly computed rather than every possibility in between.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with nearly constant time per union operation, using O(n) space for the union find structure and confirmed neighbor tracking.

---

## Final Summary

- Pattern: DSU or union find, grouping people through remembered edges and classifying each group as locked or open.
- Core Idea: locked loops contribute a fixed count, while open chains can either merge into 1 giant loop or close individually.
- Time: O(n) for the optimized method, dramatically faster than any exhaustive arrangement search.
- Space: O(n) for the optimized method.
- Most Important Observation: only the 2 extremes, full merging or full individual closing, ever need to be directly considered.
- Interview Difficulty: intermediate, requiring careful structural classification layered on top of standard union find.
- One line memory trick: locked loops always count as 1 each, open chains merge to 1 for the minimum or split apart for the maximum.

---

# Practice in the code editor

## Problem

n people came to a festival and decided to dance a few round dances. There are at least 2 people in every round dance and each person has exactly two neighbours. If there are 2 people in a round dance, then they have the same neighbour on each side. Every person takes part in exactly one round dance.

You decided to find out exactly how many dances there were. But each participant of the festival remembered exactly one neighbour: person i remembers a_i (a_i != i), one of their neighbours in their round dance. Your task is to determine what the minimum and the maximum number of round dances could be, over all divisions into round dances consistent with what everybody remembered.

For example, if there were 6 people at the festival and the remembered neighbours are [2, 1, 4, 3, 6, 5], then the minimum number of round dances is 1 (1 - 2 - 3 - 4 - 5 - 6 - 1) and the maximum is 3 (1 - 2 - 1, 3 - 4 - 3 and 5 - 6 - 5).

It is guaranteed that the input corresponds to at least one valid division into round dances.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of people. The second line contains n integers a_1, a_2, ..., a_n, where a_i is the neighbour remembered by person i.

Output format: For each test case print one line with two integers separated by a space: the minimum and the maximum possible number of round dances.

## Examples

**Example 1**

```
Input:  n = 6, a = [2, 1, 4, 3, 6, 5]
Output: 1 3
```

The remembered pairs are 1 - 2, 3 - 4 and 5 - 6. Each pair can be its own dance of 2 people, giving the maximum 3, or all pairs can be joined into one circle 1 - 2 - 3 - 4 - 5 - 6 - 1, giving the minimum 1.
**Example 2**

```
Input:  n = 6, a = [2, 3, 1, 5, 6, 4]
Output: 2 2
```

People 1, 2 and 3 already form a closed circle 1 - 2 - 3 - 1, and so do 4, 5 and 6. Closed circles cannot be merged or split, so there are always exactly 2 dances.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= a_i <= n, a_i != i`
- `The sum of n over all test cases does not exceed 2 * 10^5.`
- `The input corresponds to at least one valid division into round dances.`

## Hints

<details><summary>Hint 1</summary>

Every remembered edge confirms exactly 1 real connection.

</details>

<details><summary>Hint 2</summary>

Union every person with their remembered neighbor, then check if every group member has both neighbors confirmed.

</details>

<details><summary>Hint 3</summary>

Locked groups always contribute 1 fixed dance; open groups can merge into 1 or split apart individually.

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
        int n;
        cin >> n;
        vector<int> a(n + 1);
        for (int i = 1; i <= n; i++) cin >> a[i];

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
            int n = sc.nextInt();
            int[] a = new int[n + 1];
            for (int i = 1; i <= n; i++) a[i] = sc.nextInt();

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
        n = int(input())
        a = [0] + list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = [0, ...lines[idx++].split(' ').map(Number)];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
6
2 1 4 3 6 5
```

Expected output:

```
1 3
```
**Test 2**

Input:

```
1
6
2 3 1 5 6 4
```

Expected output:

```
2 2
```

