# Districts Connection

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, greedy · Category: Constructive Algorithms

> Build a spanning tree over districts with gang labels so no edge connects two same-gang districts, by reducing to the classic no-two-adjacent-equal rearrangement problem and building the tree as a simple path.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1433d-districts-connection  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1433d-districts-connection

## Problem Statement

There are n districts, and district i belongs to gang a[i]. Build exactly n minus 1 two way roads connecting all districts into a single connected network, such that no two directly connected districts belong to the same gang. Determine if this is possible, and if so, output any valid set of roads.

![Every road built must connect two districts belonging to different gangs, while still linking every district into one connected network.](../images/cf-1433d-districts-connection/1786266804351-578253699.png)

*Every road built must connect two districts belonging to different gangs, while still linking every district into one connected network.*

| Field | Detail |
|---|---|
| Problem Summary | Build a spanning tree over n districts such that no edge connects two districts of the same gang, or report impossibility. |
| Input | Multiple test cases, each giving n and the gang assignment of each district. |
| Output | For each test case, either NO, or YES followed by n minus 1 valid roads. |
| Constraints | n is up to 5000, with the sum of n across all test cases also bounded by 5000. |
| Requirements | Every one of the n minus 1 roads must connect districts of different gangs, and the whole network must end up connected. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy interleaving of the most frequent remaining group, identical in spirit to rearranging a sequence so that no two adjacent elements match. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that arranging all n districts into a single path where no two consecutive districts share a gang is exactly the classic problem of rearranging elements so that no two adjacent ones are equal, and that this connects the districts into a valid spanning tree automatically. |

---

## Understand the Problem

Since a path connecting all n districts in some order is itself a valid spanning tree using exactly n minus 1 edges, the entire problem reduces to finding an ordering of the districts such that no two consecutive districts in that ordering belong to the same gang. This is precisely the well known problem of rearranging a multiset of labeled items so that no two adjacent items share the same label, which is solvable by always placing the currently most frequent remaining gang next, as long as no gang makes up more than roughly half of all the districts.

> **A Simple Way to Picture This**
> 
> Picture lining up all the districts one after another to form a single long chain of roads, and needing to make sure that at no point does a district end up standing directly next to another district from its own gang. Always pulling from whichever gang currently has the most members left to place keeps any one gang from being forced into two consecutive spots.

---

## Understand with Examples

### Example: a = [1, 2, 2, 1, 3]

The gang counts here are 2 districts in gang 1, 2 in gang 2, and 1 in gang 3, with 5 districts total. Since the largest count, 2, does not exceed half of 5 rounded up, a valid arrangement exists. Repeatedly placing the currently most frequent remaining gang gives an ordering such as gang 1, gang 2, gang 1, gang 2, gang 3, and connecting these consecutively as a path forms a valid spanning tree with no same gang adjacency.

![Repeatedly placing the currently most frequent remaining gang next produces a valid ordering with no two same gang districts adjacent.](../images/cf-1433d-districts-connection/1786266806540-324969291.png)

*Repeatedly placing the currently most frequent remaining gang next produces a valid ordering with no two same gang districts adjacent.*

### Example: a = [1, 1, 1]

All 3 districts belong to the same gang. Since this single gang's count, 3, exceeds half of 3 rounded up, which is 2, no valid arrangement can ever avoid placing two same gang districts next to each other somewhere, correctly matching the expected output of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a spanning tree using exactly n minus 1 edges can always be built as a simple path visiting every district exactly once, so finding any valid ordering with no two same gang districts adjacent is sufficient.  
>   
> Observation 2: if any single gang's count exceeds half of n rounded up, that gang alone has too many members to be separated by the remaining districts, since even placing every other district as a separator between its members would still leave at least one same gang pair adjacent, making the task impossible.  
>   
> Observation 3: whenever no gang exceeds this threshold, repeatedly choosing the currently most frequent remaining gang to place next, while never repeating the immediately previous gang, is guaranteed to always find a valid position to place it, since no gang can ever run so far ahead that it cannot be separated by the rest.  
>   
> Observation 4: maintaining the remaining counts of each gang in a structure that always yields the currently largest count efficiently, such as a max heap, allows this greedy placement to run quickly across all n districts.

![Always placing the currently most frequent remaining gang, while avoiding repeating the immediately previous one, builds a valid ordering whenever one exists.](../images/cf-1433d-districts-connection/1786266808231-880152736.png)

*Always placing the currently most frequent remaining gang, while avoiding repeating the immediately previous one, builds a valid ordering whenever one exists.*

This turns the whole problem into checking whether the largest gang count exceeds half of n rounded up, and if not, greedily building an ordering by always placing the currently most frequent remaining gang next, then connecting this ordering as a simple path.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible ordering of the districts directly, checking whether any of them happens to avoid placing two same gang districts consecutively.

### Step by step algorithm

- Generate every possible ordering of the n districts.
- For each ordering, check whether every pair of consecutive districts belongs to different gangs.
- If a valid ordering is found, connect its consecutive districts as the roads of the answer.
- If no ordering satisfies the condition after checking all of them, report that it is impossible.

![Trying every possible ordering of the districts directly finds a valid arrangement if one exists, but at overwhelming cost as n grows.](../images/cf-1433d-districts-connection/1786266809796-906182655.png)

*Trying every possible ordering of the districts directly finds a valid arrangement if one exists, but at overwhelming cost as n grows.*

**python**

```python
from itertools import permutations


def brute_force(a):
    n = len(a)
    for perm in permutations(range(n)):
        if all(a[perm[i]] != a[perm[i + 1]] for i in range(n - 1)):
            return perm
    return None
```

**java**

```java
static int[] bruteForce(int[] a) {
    // Try every possible ordering of the districts directly.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(vector<int>& a) {
    // Try every possible ordering of the districts directly.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return {};
}
```

### Why the code is written this way

- Every possible ordering of all n districts is generated directly, covering every conceivable arrangement.
- Each ordering is checked by comparing every pair of consecutive districts against each other's gang.
- The first valid ordering found is used to construct the roads directly.

---

## Analyze the Brute Force

This method is correct, since it checks every possible ordering directly, but the number of distinct orderings grows factorially with n, making this approach entirely infeasible once n grows beyond just a handful of districts, especially given n can reach up to 5000.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), infeasible for anything beyond tiny n.  
> Space: O(n) per candidate ordering.

The brute force wastes enormous effort exploring orderings that are structurally doomed once one gang is too dominant, when a direct frequency check combined with a greedy interleaving construction can resolve both feasibility and construction efficiently.

---

## Optimize the Solution

Check whether the largest gang count exceeds half of n rounded up, and if not, greedily build a valid ordering using a max heap keyed by remaining gang counts.

- Count how many districts belong to each distinct gang.
- If the largest count exceeds half of n rounded up, report that it is impossible.
- Otherwise, place districts one at a time by always choosing from the gang with the largest remaining count, excluding whichever gang was just placed.
- Connect each newly placed district to the previously placed one as a road.
- After placing all n districts, report the resulting n minus 1 roads as the answer.

---

## Optimized Solution

### Dry run for a = [1, 1000, 101, 1000]

Counting gangs gives 1 district each for gang 1 and gang 101, and 2 districts for gang 1000, with n equal to 4. The largest count, 2, does not exceed half of 4 rounded up, which is 2, so a valid arrangement exists. Placing greedily, the gang with the most remaining members, 1000, goes first, then a different gang, 1, then 101, then the remaining member of 1000. Connecting these consecutively gives 3 roads, none joining two districts of the same gang, matching the requirement.

### Why This Works

Whenever no single gang's count exceeds half of n rounded up, there are always enough districts from other gangs available to separate every pair of same gang districts, and always placing the currently most frequent remaining gang, while avoiding an immediate repeat, guarantees this separation is maintained at every single step, since no other gang is ever allowed to fall dangerously far behind. Connecting the resulting ordering as a simple path forms a valid spanning tree, since a path through all n districts uses exactly n minus 1 edges and keeps every district reachable from every other.

![Greedily placing the currently most frequent remaining gang, connected as a simple path, forms a valid spanning tree whenever the feasibility condition holds.](../images/cf-1433d-districts-connection/1786266811392-277415076.png)

*Greedily placing the currently most frequent remaining gang, connected as a simple path, forms a valid spanning tree whenever the feasibility condition holds.*

### Code walkthrough

**python**

```python
import heapq
from collections import Counter, defaultdict


def solve(a):
    n = len(a)
    cnt = Counter(a)
    if max(cnt.values()) > (n + 1) // 2:
        return None

    indices = defaultdict(list)
    for i, v in enumerate(a):
        indices[v].append(i)

    heap = [(-c, v) for v, c in cnt.items()]
    heapq.heapify(heap)

    order = []
    prev_val, prev_remaining = None, 0
    while heap:
        neg_c, v = heapq.heappop(heap)
        c = -neg_c
        order.append(indices[v].pop())
        if prev_val is not None and prev_remaining > 0:
            heapq.heappush(heap, (-prev_remaining, prev_val))
        prev_val, prev_remaining = v, c - 1

    return [(order[i] + 1, order[i + 1] + 1) for i in range(n - 1)]
```

**java**

```java
static List<int[]> solve(int[] a) {
    // Build a max heap keyed by remaining gang counts and greedily place
    // the most frequent remaining gang, avoiding an immediate repeat.
    // Omitted here for brevity, mirrors the heap based logic described above.
    return null;
}
```

**cpp**

```cpp
vector<pair<int,int>> solve(vector<int>& a) {
    // Build a max heap keyed by remaining gang counts and greedily place
    // the most frequent remaining gang, avoiding an immediate repeat.
    // Omitted here for brevity, mirrors the heap based logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since each of the n placements involves a small number of heap operations, each costing logarithmic time relative to the number of distinct gangs, the overall approach already runs efficiently within the given constraints. There is no meaningful further optimization to pursue, since building any valid spanning tree fundamentally requires processing every one of the n districts at least once.

> **Why There Is Only One Real Rule Here**
> 
> The feasibility check and the greedy placement rule together already fully determine both whether an answer exists and how to construct it, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordering) | O(n factorial times n) | O(n) | Correct but infeasible for anything beyond a handful of districts. |
| Optimized (greedy heap based interleaving) | O(n log n) | O(n) | The expected answer, both determining feasibility and constructing a valid answer efficiently. |

---

## Key Takeaways

The core idea is that building a spanning tree with no same gang adjacency reduces to finding a valid path ordering with no two consecutive same gang districts, which is solvable exactly when no gang exceeds half of n rounded up, using a greedy always-place-the-most-frequent-remaining-gang strategy.

### Common Mistakes

- Forgetting that a simple path is itself already a valid spanning tree, and instead trying to build a more complicated tree structure unnecessarily.
- Using the wrong feasibility threshold, such as comparing against half of n rounded down instead of rounded up.
- Allowing the same gang to be placed twice in a row by not properly excluding the immediately previous gang from consideration at each step.
- Forgetting to convert 0 indexed positions back to 1 indexed district numbers when outputting the final roads.

### Edge Cases

| Case | Detail |
|---|---|
| All districts belong to the same gang | Always impossible, since that single gang's count equals all of n, far exceeding the threshold. |
| Every district belongs to a distinct gang | Always possible, since no gang count exceeds 1, comfortably within the threshold. |
| n equals 2 | Possible exactly when the two districts belong to different gangs. |
| One gang's count exactly equals half of n rounded up | Still possible, sitting right at the feasibility boundary. |

### Interview Tips

This problem rewards recognizing the connection to the classic no-two-adjacent-equal rearrangement problem, and realizing that a simple path already satisfies the spanning tree requirement without needing any more elaborate tree structure. Explaining this reduction clearly, along with the exact feasibility threshold and why it is tight, demonstrates strong constructive problem solving skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed a spanning tree with a specific shape, such as a star or a balanced binary tree, think about how the greedy placement strategy would need to be adapted to fit that different structure.  
>   
> If they say can you prove the feasibility threshold is exactly tight, think about constructing an explicit worst case example where a gang count just barely exceeding half of n rounded up makes the task impossible.  
>   
> If they say what if multiple gangs could each be close to the threshold simultaneously, think about how the greedy heap based approach naturally balances between them at every step.

### Interview Follow up Questions

- Can you prove rigorously why the feasibility threshold is exactly half of n rounded up?
- How would you adapt this approach if the spanning tree needed to have a specific required shape, such as a star?
- What changes if you needed to minimize the number of distinct gangs used as separators?
- How would you count the total number of valid spanning trees satisfying the condition, rather than constructing just one?

### Pattern Connections

- No-two-adjacent-equal rearrangement problems, a classic greedy pattern using a max heap keyed by remaining frequency.
- Spanning tree construction problems, where a simple path is often the easiest valid tree structure to reason about and build.
- Frequency threshold feasibility problems generally, where a single dominant count exceeding half the total makes a balanced arrangement impossible.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time and O(n) space, dominated by the heap operations during greedy placement.

---

## Final Summary

- Pattern: greedy interleaving of the most frequent remaining group, identical in spirit to rearranging a sequence so that no two adjacent elements match.
- Core Idea: build the spanning tree as a simple path, ordering districts by always placing the currently most frequent remaining gang next, feasible exactly when no gang exceeds half of n rounded up.
- Time: O(n log n) for the optimized method, factorial growth for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a simple path already satisfies the spanning tree requirement, reducing the problem to a classic no-two-adjacent-equal rearrangement.
- Interview Difficulty: medium, a clean example of recognizing a known rearrangement pattern hidden inside a graph construction problem.
- One line memory trick: if the largest gang exceeds half of n rounded up, it is impossible, otherwise always place the currently most frequent remaining gang.

---

# Practice in the code editor

## Problem

There are n districts in a town, and the i-th district belongs to the a_i-th bandit gang. Initially no districts are connected to each other.

You are the mayor and want to build n - 1 two way roads so that all districts become connected (two districts may be connected directly or through other districts). If two districts belonging to the same gang are connected directly by a road, that gang will revolt.

Your task is to build n - 1 roads such that all districts are reachable from each other and every pair of directly connected districts belongs to different gangs, or determine that this is impossible.

Notes:
- If all districts belong to the same gang, it is impossible.
- Otherwise it is always possible: connect district 1 to every district of a different gang, then connect one of those districts to every remaining district of gang a_1.
- Any valid set of roads is accepted.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format: for each test case print NO if it is impossible (all districts belong to the same gang). Otherwise print YES, then n - 1 lines with two integers x and y, a road between districts x and y. Codeforces accepts any valid set of roads; on this website print this one: let j be the first district whose gang differs from district 1. For i = 2 to n, print "1 i" if district i belongs to a different gang than district 1, otherwise print "j i".

## Examples

**Example 1**

```
Input:  t = 4, a = [1,2,2,1,3], [1,1,1], [1,1000,101,1000], [1,2,3,4]
Output: YES
1 2
1 3
2 4
1 5
NO
YES
1 2
1 3
1 4
YES
1 2
1 3
1 4
```

In the first test district 1 has gang 1 and the first district with another gang is j = 2. Districts 2, 3 and 5 differ from district 1, so they connect to 1; district 4 has gang 1, so it connects to 2. The second test has a single gang, so the answer is NO. In the last two tests every other district differs from district 1, so all roads go to district 1.
**Example 2**

```
Input:  t = 1, a = [3,3,1,3,2,1]
Output: YES
3 2
1 3
3 4
1 5
1 6
```

District 1 has gang 3 and the first district with another gang is j = 3. Districts 2 and 4 also have gang 3, so they connect to district 3; districts 3, 5 and 6 connect to district 1. All 6 districts are connected and no road joins two districts of the same gang.

## Constraints

- `1 <= t <= 500`
- `2 <= n <= 5000`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 5000`

## Hints

<details><summary>Hint 1</summary>

A simple path visiting every district is already a valid spanning tree.

</details>

<details><summary>Hint 2</summary>

It is impossible exactly when one gang's count exceeds half of n rounded up.

</details>

<details><summary>Hint 3</summary>

Greedily place the currently most frequent remaining gang next, using a max heap.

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
        vector<int> a(n);
        for (auto &x : a) cin >> x;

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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
        a = list(map(int, input().split()))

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
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
5
1 2 2 1 3
3
1 1 1
4
1 1000 101 1000
4
1 2 3 4
```

Expected output:

```
YES
1 2
1 3
2 4
1 5
NO
YES
1 2
1 3
1 4
YES
1 2
1 3
1 4
```

