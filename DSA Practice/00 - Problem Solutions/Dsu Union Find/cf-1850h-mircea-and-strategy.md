# The Third Letter

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dsu, union-find, weighted-union-find · Category: Dsu Union Find

> Determine whether soldiers can be assigned camp positions satisfying every relative distance condition, using weighted union find to track a numeric offset per node and detect contradictions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1850h-mircea-and-strategy  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1850h-mircea-and-strategy

## Problem Statement

There are n soldiers, each assigned to a camp located at some integer point on a number line, with multiple soldiers allowed to share the same camp. There are m conditions, each stating that soldier a should be exactly d meters in front of soldier b, where a negative d means a should instead be behind b. Determine whether an assignment of camp positions exists that satisfies every single condition.

![Every condition fixes the exact distance between 2 soldiers' positions, and following a chain of these conditions must never produce 2 different required distances between the same pair.](../images/cf-1850h-mircea-and-strategy/1786304159705-801309213.png)

*Every condition fixes the exact distance between 2 soldiers' positions, and following a chain of these conditions must never produce 2 different required distances between the same pair.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether an assignment of integer positions to soldiers exists satisfying every given relative distance condition. |
| Input | The number of soldiers and conditions, followed by each condition giving 2 soldiers and their required signed distance apart. |
| Output | YES if a valid assignment exists, otherwise NO. |
| Constraints | n up to 200000, m up to n, with distances up to 1000000000 in magnitude, and the total n across test cases bounded by 200000. |
| Requirements | Every condition must be simultaneously satisfiable by some single consistent assignment of positions. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Weighted union find, where each node tracks not just its group membership but also its exact offset relative to its group's representative, allowing consistency to be checked whenever 2 already connected nodes are linked again. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Weighted Union Find |
| Interview Focus | Recognizing that a standard union find structure can be extended to track a running numeric offset alongside group membership, and that checking for contradictions only ever needs to happen when a condition connects 2 nodes that are already in the same group. |

---

## Understand the Problem

Every condition directly fixes the exact required distance between 2 specific soldiers, and since these conditions can chain together transitively, connecting 1 soldier to another indirectly through a sequence of other soldiers, the true question becomes whether every chain of conditions consistently agrees on the exact relative position between any 2 soldiers they connect. Whenever a new condition links 2 soldiers who are already indirectly connected through previous conditions, the newly required distance must exactly match whatever distance is already implied by the existing chain, or else no valid assignment can possibly exist.

> **A Simple Way to Picture This**
> 
> Picture people standing along an invisible number line, where every rule tells 2 specific people exactly how far apart they must stand. As long as every new rule agrees with whatever distance is already implied by earlier rules connecting those same 2 people through a chain of others, everyone can be placed consistently, but the moment 2 rules disagree about the same pair, no valid arrangement can ever exist.

---

## Understand with Examples

### Example: conditions (1,2,2), (2,3,4), (4,2,-6)

The first condition places soldier 1 exactly 2 meters ahead of soldier 2. The second condition places soldier 2 exactly 4 meters ahead of soldier 3. The third condition places soldier 4 exactly 6 meters behind soldier 2. Every one of these conditions connects previously unconnected soldiers, so there is never any conflicting requirement between the same pair, and a valid assignment, such as soldier 3 at position 9, soldier 2 at position 5, soldier 1 at position 3, and soldier 4 at position 11, satisfies every condition, giving an answer of YES.

![Each new condition here connects previously unconnected soldiers, so no contradiction can ever arise, allowing a fully consistent assignment.](../images/cf-1850h-mircea-and-strategy/1786304161764-77009778.png)

*Each new condition here connects previously unconnected soldiers, so no contradiction can ever arise, allowing a fully consistent assignment.*

### Example: conditions (1,2,5), (1,2,4)

The first condition requires soldier 1 to be exactly 5 meters ahead of soldier 2. The second condition requires soldier 1 to be exactly 4 meters ahead of soldier 2 instead. Since these 2 conditions directly contradict each other about the exact same pair of soldiers, no valid assignment can possibly satisfy both simultaneously, giving an answer of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every condition can be thought of as directly fixing the difference in position between 2 soldiers, a relationship that chains together transitively across multiple conditions.  
>   
> Observation 2: a standard union find structure can be extended so that every node also tracks its own numeric offset relative to whatever node currently represents its entire connected group.  
>   
> Observation 3: whenever a new condition connects 2 soldiers who are already in the same group, their currently tracked offsets can be directly compared against the newly required distance to check for a contradiction.  
>   
> Observation 4: whenever a new condition connects 2 soldiers from 2 different groups, the groups can simply be merged together, with the newly required distance determining exactly how to correctly adjust the offsets during the merge.

![Extending union find to track a numeric offset per node, checked whenever 2 already connected nodes are linked again, directly detects any contradiction.](../images/cf-1850h-mircea-and-strategy/1786304163449-796832445.png)

*Extending union find to track a numeric offset per node, checked whenever 2 already connected nodes are linked again, directly detects any contradiction.*

This turns the whole problem into a weighted union find construction, merging groups while tracking relative offsets, and checking for a contradiction only when a condition connects 2 nodes already in the same group.

---

## Brute Force Solution

A more roundabout way to solve this is to directly build a graph where every condition becomes a labeled connection, then for every connected group of soldiers, attempt to actually assign concrete positions by traversing outward from any starting soldier and checking for any conflicting assignment along the way.

### Step by step algorithm

- Build a graph where every condition adds a labeled connection between the 2 mentioned soldiers, storing the exact required signed distance.
- For every connected group of soldiers, pick any 1 soldier as a starting reference point and assign it an arbitrary position.
- Traverse outward through the group, assigning every other soldier's position based on the labeled connections encountered along the way.
- Whenever a soldier is reached through more than 1 path, verify that every path assigns it the exact same position, reporting a contradiction if not.

![Explicitly traversing every connected group and assigning concrete positions works correctly but requires careful handling of every possible revisit.](../images/cf-1850h-mircea-and-strategy/1786304165050-537576138.png)

*Explicitly traversing every connected group and assigning concrete positions works correctly but requires careful handling of every possible revisit.*

**python**

```python
def brute_force(n, conditions):
    from collections import defaultdict

    adj = defaultdict(list)
    for a, b, d in conditions:
        adj[a].append((b, -d))
        adj[b].append((a, d))

    assigned = {}
    for start in range(1, n + 1):
        if start in assigned:
            continue
        assigned[start] = 0
        stack = [start]
        while stack:
            cur = stack.pop()
            for nxt, delta in adj[cur]:
                expected = assigned[cur] + delta
                if nxt in assigned:
                    if assigned[nxt] != expected:
                        return "NO"
                else:
                    assigned[nxt] = expected
                    stack.append(nxt)
    return "YES"
```

**java**

```java
static String bruteForce(int n, int[][] conditions) {
    // Build an explicit labeled graph, then traverse each connected
    // group assigning positions and checking for conflicts.
    // Omitted here for brevity, mirrors the direct traversal above.
    return "YES";
}
```

**cpp**

```cpp
string bruteForce(int n, vector<array<int,3>>& conditions) {
    // Build an explicit labeled graph, then traverse each connected
    // group assigning positions and checking for conflicts.
    // Omitted here for brevity, mirrors the direct traversal above.
    return "YES";
}
```

### Why the code is written this way

- Every condition is stored as a labeled bidirectional connection, tracking the exact required offset in both directions.
- Traversal assigns concrete positions starting from an arbitrary reference point within each connected group.
- A conflict is detected the moment a soldier is reached again through a different path with a different implied position.

---

## Analyze the Brute Force

This method is actually already close to optimal in terms of time complexity, since a single traversal per connected group runs in linear time overall. The main distinction from a weighted union find approach is that this traversal based method explicitly assigns concrete positions everywhere, while a weighted union find structure achieves the same correctness more compactly by tracking only relative offsets and merging groups incrementally.

> **Time and Space Complexity**
> 
> Time: O(n plus m), since every soldier and condition is processed a constant number of times.  
> Space: O(n plus m) for storing the labeled graph and assigned positions.

Both this traversal based approach and a weighted union find approach achieve the same overall efficiency here, but weighted union find tends to integrate more naturally when conditions arrive incrementally or need to be processed alongside other union find based logic.

---

## Optimize the Solution

Use a weighted union find structure, where every node tracks its exact offset relative to its group's representative, merging groups together as conditions are processed and checking for a contradiction whenever a condition connects 2 nodes already sharing the same group.

- Initialize a union find structure with 1 node per soldier, along with an offset value for every node, initially 0.
- For every condition, find each soldier's group representative while accumulating their true offset relative to that representative through path compression.
- If both soldiers already share the same representative, check whether their offsets are consistent with the newly required distance, reporting a contradiction if not.
- Otherwise, merge the 2 groups together, computing the correct offset adjustment so that the newly required distance is properly satisfied.

---

## Optimized Solution

### Dry run for conditions (1,2,2), (2,3,4), (4,2,-6)

Processing the first condition merges soldiers 1 and 2 into 1 group, recording that soldier 1 sits 2 meters ahead of soldier 2. Processing the second condition merges this group with soldier 3, recording that soldier 2 sits 4 meters ahead of soldier 3, which also correctly implies soldier 1 sits 6 meters ahead of soldier 3 through the tracked offsets. Processing the third condition merges soldier 4 into the same group, recording that soldier 4 sits 6 meters behind soldier 2. Since every condition connects previously separate groups, no contradiction is ever triggered, giving a final answer of YES, matching the expected output.

### Why This Works

Since a weighted union find structure correctly and efficiently merges nodes into their true connected groups while consistently tracking every node's true offset relative to its group's representative, checking a newly required distance against 2 already tracked offsets exactly determines whether that requirement is consistent with everything already established. Because every valid assignment only ever depends on relative distances, not absolute positions, freely choosing any single representative's position within each final group and deriving every other position from the tracked offsets always produces a fully valid assignment whenever no contradiction was ever detected.

![Weighted union find correctly tracks every node's true relative offset, making contradiction detection a direct and complete correctness check.](../images/cf-1850h-mircea-and-strategy/1786304166675-715216070.png)

*Weighted union find correctly tracks every node's true relative offset, making contradiction detection a direct and complete correctness check.*

### Code walkthrough

**python**

```python
class WeightedDSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.offset = [0] * (n + 1)

    def find(self, x):
        if self.parent[x] == x:
            return x, 0
        root, p = self.find(self.parent[x])
        self.parent[x] = root
        self.offset[x] += p
        return root, self.offset[x]

    def union(self, a, b, d):
        ra, pa = self.find(a)
        rb, pb = self.find(b)
        if ra == rb:
            return (pa - pb) == d
        self.parent[ra] = rb
        self.offset[ra] = pb + d - pa
        return True


def solve(n, conditions):
    dsu = WeightedDSU(n)
    for a, b, d in conditions:
        if not dsu.union(a, b, d):
            return "NO"
    return "YES"
```

**java**

```java
static String solve(int n, int[][] conditions) {
    // Track group membership plus a numeric offset per node,
    // checking consistency whenever nodes already share a group.
    // Omitted here for brevity, mirrors the logic described above.
    return "YES";
}
```

**cpp**

```cpp
string solve(int n, vector<array<int,3>>& conditions) {
    // Track group membership plus a numeric offset per node,
    // checking consistency whenever nodes already share a group.
    // Omitted here for brevity, mirrors the logic described above.
    return "YES";
}
```

---

## Further Optimization (If Possible)

Since weighted union find with path compression runs in nearly constant time per operation, and every condition triggers exactly 1 find and possibly 1 union operation, this approach already runs in essentially linear time relative to n plus m, matching the theoretical lower bound since every condition must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every node's true relative offset is correctly tracked through the weighted union find structure, checking a newly required distance against 2 already known offsets is already the simplest possible way to detect a contradiction.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explicit position assignment traversal) | O(n plus m) | O(n plus m) | Correct and equally efficient, a valid alternative using explicit traversal. |
| Optimized (weighted union find) | O(n plus m) with nearly constant time per operation | O(n) | The expected answer, cleanly demonstrating the weighted union find extension. |

---

## Key Takeaways

The core idea is that extending union find to track a numeric offset per node, alongside standard group membership, allows every condition to be checked for consistency the moment it connects 2 nodes already sharing a group, directly and efficiently determining whether a valid assignment exists.

### Common Mistakes

- Forgetting to correctly accumulate the offset during path compression, leading to incorrect relative distance calculations.
- Mixing up the sign convention for the required distance, confusing which soldier should be ahead versus behind the other.
- Only checking for contradictions when explicitly expected, instead of checking every single time 2 already connected nodes are linked again.
- Not realizing that absolute positions are never actually needed, only consistent relative offsets, which simplifies the entire construction.

### Edge Cases

| Case | Detail |
|---|---|
| A condition connecting 2 soldiers who are already directly connected by an earlier condition | Requires an immediate consistency check against the exact same required distance. |
| A long chain of conditions connecting many soldiers together indirectly | The weighted union find structure correctly accumulates the true relative offset across the entire chain. |
| A distance of exactly 0 between 2 soldiers | Simply means those 2 soldiers must occupy the exact same camp position, handled naturally by the same technique. |
| Multiple completely independent groups of soldiers with no conditions connecting them | Each group can be assigned positions entirely independently of every other group. |

### Interview Tips

This problem rewards recognizing that union find can be extended well beyond simple group membership, tracking an additional numeric relationship per node that enables detecting contradictions in systems of relative constraints. Clearly explaining why checking consistency only matters when 2 nodes are already in the same group, and never when merging genuinely separate groups, demonstrates a solid grasp of exactly where the real risk of contradiction lies.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to output 1 valid concrete assignment of positions, not just decide if one exists, think about picking any position for each group's representative and deriving every other position from the tracked offsets.  
>   
> If they say can you solve this without weighted union find, think about the equally valid explicit traversal approach that directly assigns concrete positions.  
>   
> If they say what if conditions could later be removed, think about how union find structures generally do not support efficient removal, likely requiring an entirely different incremental or offline approach.

### Interview Follow up Questions

- How would you output 1 actual valid assignment of positions, not just determine whether one exists?
- Can you solve this using an explicit traversal based approach instead of weighted union find, and how would it compare?
- What if conditions could later be removed, how would you approach maintaining consistency efficiently then?
- How would this technique extend to constraints involving ratios or multiplicative relationships instead of additive distances?

### Pattern Connections

- Weighted union find, a powerful extension of standard union find used whenever relative numeric relationships must be tracked alongside group membership.
- Consistency checking in systems of relative constraints, a recurring theme across many scheduling and relative positioning problems.
- Path compression combined with accumulated offset tracking, a technique that generalizes well to other relative relationship problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time with nearly constant time per operation, using O(n) space for the weighted union find structure.

---

## Final Summary

- Pattern: weighted union find, tracking a numeric offset per node alongside standard group membership.
- Core Idea: a contradiction can only ever arise when a condition connects 2 nodes that already share the same group.
- Time: O(n plus m) for the optimized method, matching the traversal based brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: only relative offsets ever matter, never absolute positions, simplifying the entire construction.
- Interview Difficulty: advanced, requiring the specific extension of union find to track numeric offsets.
- One line memory trick: track group plus offset per node, check consistency only when merging within the same group.

---

# Practice in the code editor

## Problem

In order to win his toughest battle, Mircea came up with a great strategy for his army. He has n soldiers and decided to arrange them in camps. Each soldier has to belong to exactly one camp, and there is one camp at each integer point on the x axis (from minus infinity to plus infinity).

The strategy consists of m conditions. Condition i says that soldier a_i should belong to a camp that is situated d_i meters in front of the camp that soldier b_i belongs to. If d_i < 0, then a_i's camp should be -d_i meters behind b_i's camp. In other words, if soldier j stands at position x_j, condition i requires x_{a_i} = x_{b_i} + d_i.

Now Mircea wonders whether there exists an arrangement of the soldiers that respects all the conditions, and he asks for your help. Note that two different soldiers may be placed in the same camp, and soldiers that appear in no condition can be placed anywhere.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing two integers n and m, the number of soldiers and the number of conditions. Each of the next m lines contains three integers a_i, b_i and d_i describing one condition.

Output format: For each test case print one line: YES if there is an arrangement of the n soldiers that satisfies all m conditions, and NO otherwise.

## Examples

**Example 1**

```
Input:  n = 5, m = 3, conditions = [[1, 2, 2], [2, 3, 4], [4, 2, -6]]
Output: YES
```

Put soldier 3 at position 0. Then soldier 2 is at 4 (4 meters in front of soldier 3), soldier 1 is at 6 (2 meters in front of soldier 2) and soldier 4 is at -2 (6 meters behind soldier 2). Soldier 5 can stand anywhere. All conditions hold, so the answer is YES.
**Example 2**

```
Input:  n = 2, m = 2, conditions = [[1, 2, 5], [1, 2, 4]]
Output: NO
```

Soldier 1 would have to be both 5 and 4 meters in front of soldier 2, which is impossible. The answer is NO.

## Constraints

- `1 <= t <= 100`
- `2 <= n <= 2 * 10^5`
- `1 <= m <= n`
- `1 <= a_i, b_i <= n, a_i != b_i`
- `-10^9 <= d_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5, and so does the sum of m.`

## Hints

<details><summary>Hint 1</summary>

Track each node's numeric offset relative to its group's representative.

</details>

<details><summary>Hint 2</summary>

Merging separate groups never causes a contradiction.

</details>

<details><summary>Hint 3</summary>

Check consistency only when a condition connects 2 nodes already in the same group.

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
        int n, m;
        cin >> n >> m;
        vector<array<long long,3>> conditions(m);
        for (auto &c : conditions) cin >> c[0] >> c[1] >> c[2];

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
            int n = sc.nextInt(), m = sc.nextInt();
            long[][] conditions = new long[m][3];
            for (int i = 0; i < m; i++) { conditions[i][0] = sc.nextLong(); conditions[i][1] = sc.nextLong(); conditions[i][2] = sc.nextLong(); }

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
        n, m = map(int, input().split())
        conditions = [tuple(map(int, input().split())) for _ in range(m)]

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
  const [n, m] = lines[idx++].split(' ').map(Number);
  const conditions = [];
  for (let i = 0; i < m; i++) conditions.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
5 3
1 2 2
2 3 4
4 2 -6
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
2 2
1 2 5
1 2 4
```

Expected output:

```
NO
```

