# Mouse Hunt

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: dfs-and-similar, graphs · Category: CF data Structures

> Guaranteeing capture of a mouse starting from any room in a functional graph, by finding every distinct cycle and trapping only its cheapest room.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1027d-mouse-hunt  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1027d-mouse-hunt

## 1. Problem Statement

There are n rooms, and each room i has a fixed next room a_i, meaning a mouse currently in room i will move to room a_i one second later, forever following this same rule. Setting a trap in room i costs c_i burles. The mouse could start in absolutely any room, and we do not know which one. We need to choose a set of rooms to trap, spending as little as possible, so that no matter which room the mouse starts in, it is guaranteed to eventually land in a trapped room.

![Every room points to exactly one next room, and traps must guarantee capture no matter where the mouse starts.](../images/cf-1027d-mouse-hunt/1786228963806-130090677.png)

*Every room points to exactly one next room, and traps must guarantee capture no matter where the mouse starts.*

| Field | Detail |
|---|---|
| Problem Summary | Choose the cheapest set of rooms to trap so that starting from any room, the mouse is guaranteed to eventually reach a trapped room. |
| Input | First line has n. Second line has the n trap costs. Third line has the n next room values. |
| Output | The minimum total cost needed to guarantee capture from every possible starting room. |
| Constraints | 1 <= n <= 200000, 1 <= c_i <= 10000, and 1 <= a_i <= n. |
| Requirements | Every one of the n possible starting rooms must eventually reach a trap, with no exceptions. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Functional graph cycle detection, since every room has exactly one outgoing connection. |
| Difficulty | Intermediate |
| Tags | DFS and Similar, Graphs |
| Interview Focus | Recognizing that with exactly one outgoing edge per node, every path eventually settles into a repeating loop, and only those loops actually need to be covered by a trap. |

---

## 3. Understand the Problem

Since every room points to exactly one next room, following the arrows from any starting room for long enough always eventually leads into a repeating cycle of rooms, because with only finitely many rooms, some room must eventually be revisited. Rooms that are not themselves part of a cycle only ever feed into one, they are never revisited on their own, so trapping them does nothing to guarantee capture for a mouse that starts somewhere else entirely and never passes through that specific room. The only rooms that truly need a trap are the ones that lie on a cycle, since a cycle keeps repeating forever, and the mouse must eventually enter one of the cycles reachable from wherever it started.

> **A Simple Way to Picture This**
> 
> Picture a set of one way slides that eventually spiral into a handful of separate merry go rounds. No matter which slide you start on, you eventually end up riding one specific merry go round forever. Placing a single sticky trap anywhere on each merry go round is enough to guarantee catching anyone who ends up on it, and placing traps on the slides themselves is a waste, since not everyone passes through any particular slide.

---

## 4. Understand with Examples

### Example: two separate cycles

With next room values 1, 3, 4, 3, 3 for rooms 1 through 5, room 1 points to itself, forming a tiny cycle containing just room 1. Rooms 3 and 4 point to each other, forming a second cycle. Room 2 and room 5 are not on any cycle themselves, they simply flow into the cycle formed by rooms 3 and 4. Trapping the cheapest room in each of these two separate cycles is enough to guarantee capture from every starting room.

![Following any room's arrows eventually settles into one of a small number of separate repeating cycles.](../images/cf-1027d-mouse-hunt/1786228967878-873905985.png)

*Following any room's arrows eventually settles into one of a small number of separate repeating cycles.*

### Example: a room already on a cycle

If the mouse starts directly on a cycle, it never leaves that cycle at all, simply looping through the same rooms forever, which is exactly why placing even a single trap somewhere on that cycle is enough to guarantee it eventually lands there.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every room has exactly one outgoing connection, following any room's path for long enough always eventually reaches a repeating cycle.  
>   
> Observation 2: rooms that are not themselves part of a cycle never need to be trapped directly, since a mouse starting elsewhere might never pass through them at all.  
>   
> Observation 3: every cycle needs at least one trap somewhere on it, and exactly one is always enough, since the mouse loops through every room on that cycle forever once it arrives.  
>   
> Observation 4: choosing the single cheapest room on each separate cycle, and summing these cheapest costs across every distinct cycle, gives the minimum possible total cost.

![Only the rooms that lie on a repeating cycle ever truly need a trap, and the cheapest room on each cycle is always enough.](../images/cf-1027d-mouse-hunt/1786228973931-72771330.png)

*Only the rooms that lie on a repeating cycle ever truly need a trap, and the cheapest room on each cycle is always enough.*

This turns a problem that looks like it needs checking an enormous number of possible trap combinations into simply finding every cycle and picking its cheapest room.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try every possible subset of rooms to trap, simulate every possible starting room against that subset, and keep the cheapest subset that guarantees capture everywhere.

### Step by step algorithm

- Generate every possible subset of the n rooms as a candidate set of traps.
- For each candidate subset, simulate the mouse starting from every single room, following the next room values until it either hits a trap or starts repeating without one.
- Keep the subset valid only if every single starting room eventually hits a trap.
- Track the cheapest valid subset found across every possibility tried.

![Trying every possible subset of trapped rooms eventually finds the cheapest guaranteed solution, but the number of subsets grows far too quickly.](../images/cf-1027d-mouse-hunt/1786228988095-674692600.png)

*Trying every possible subset of trapped rooms eventually finds the cheapest guaranteed solution, but the number of subsets grows far too quickly.*

**python**

```python
from itertools import combinations


def guarantees_capture(n, a, traps):
    trap_set = set(traps)
    for start in range(1, n + 1):
        cur = start
        seen = set()
        caught = False
        for _ in range(n + 1):
            if cur in trap_set:
                caught = True
                break
            if cur in seen:
                break
            seen.add(cur)
            cur = a[cur]
        if not caught:
            return False
    return True


def main():
    n = int(input())
    c = [0] + list(map(int, input().split()))
    a = [0] + list(map(int, input().split()))

    rooms = list(range(1, n + 1))
    best = None
    # trying every possible subset of rooms to trap is correct
    # but explodes far too quickly to ever finish
    for size in range(n + 1):
        for combo in combinations(rooms, size):
            if guarantees_capture(n, a, combo):
                cost = sum(c[r] for r in combo)
                if best is None or cost < best:
                    best = cost
        if best is not None:
            break

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible subset of rooms to trap, and simulating every
// starting room against each subset, is only shown conceptually here,
// since the number of subsets doubles with every extra room.
public class Main {
    public static void main(String[] args) {
        // A real brute force would enumerate every subset of rooms,
        // check whether every possible starting room eventually hits
        // a trap, and keep the cheapest subset that guarantees this.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible subset of rooms to trap, and simulating every
// starting room against each subset, is only shown conceptually here,
// since the number of subsets doubles with every extra room.
int main() {
    // A real brute force would enumerate every subset of rooms,
    // check whether every possible starting room eventually hits
    // a trap, and keep the cheapest subset that guarantees this.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem's requirement to guarantee capture from any starting room, making correctness obvious.
- There are 2 to the power n possible subsets, a number that becomes unmanageable almost immediately.
- Simulating every one of the n starting rooms for every subset also adds significant extra work on top of that.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible subset of trapped rooms against every possible starting room before accepting the cheapest one that works.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), since every one of the 2 raised to n subsets needs a simulation for every starting room.  
> Space: O(n), to store the current subset being tested.

With n allowed up to 200000, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of searching over subsets, we directly find every distinct cycle in the room connections using one linear pass, and add the cheapest room's cost from each cycle found to the running total.

- Keep a state for every room, tracking whether it is unvisited, currently being explored, or fully finished.
- For every unvisited room, follow its chain of next rooms, marking each room along the way as currently being explored, until reaching a room that is no longer unvisited.
- If that room is marked as currently being explored, it means a brand new cycle was just found, starting from that room's position in the current chain.
- Add the cheapest room's cost within that newly found cycle to the running total, then mark every room in the current chain as fully finished before moving to the next unvisited room.

---

## 9. Optimized Solution

### Dry run on the first sample

With next room values 1, 3, 4, 3, 3 and costs 1, 2, 3, 2, 10, starting the exploration from room 1 immediately finds it points to itself, forming a one room cycle with cost 1. Starting from room 2, the chain goes 2 then 3 then 4 then back to 3, and since 3 is already marked as currently being explored at that point, a new cycle containing rooms 3 and 4 is found, with costs 3 and 2, so the cheaper cost of 2 is added. Room 5 simply flows into this already finished cycle and needs no further action. The total becomes 1 plus 2, which is 3, matching the known correct answer.

### Why This Works

Since every room has exactly one outgoing connection, tracing any unvisited room's chain either reaches an already fully finished room, meaning it safely merges into a cycle already accounted for, or reaches a room still marked as currently being explored, which can only happen by looping back onto the current chain itself, revealing a brand new cycle. Because only rooms actually on a cycle need trapping, and one cheap trap per cycle is always sufficient, summing the cheapest cost found in each distinct cycle discovered this way gives exactly the minimum total cost required.

![Tracing each unvisited room's chain either merges into an already handled cycle or reveals a brand new one to account for.](../images/cf-1027d-mouse-hunt/1786228993527-868054073.png)

*Tracing each unvisited room's chain either merges into an already handled cycle or reveals a brand new one to account for.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    c = [0] + list(map(int, input().split()))
    a = [0] + list(map(int, input().split()))

    state = [0] * (n + 1)  # 0 = unvisited, 1 = on current path, 2 = fully done
    total = 0

    for start in range(1, n + 1):
        if state[start] != 0:
            continue
        path = []
        cur = start
        while state[cur] == 0:
            state[cur] = 1
            path.append(cur)
            cur = a[cur]

        if state[cur] == 1:
            # cur is part of the current path, so a fresh cycle was found
            cycle_start = path.index(cur)
            cycle = path[cycle_start:]
            total += min(c[room] for room in cycle)

        for room in path:
            state[room] = 2

    print(total)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] c = new int[n + 1];
        for (int i = 1; i <= n; i++) c[i] = sc.nextInt();
        int[] a = new int[n + 1];
        for (int i = 1; i <= n; i++) a[i] = sc.nextInt();

        int[] state = new int[n + 1];
        long total = 0;

        for (int start = 1; start <= n; start++) {
            if (state[start] != 0) continue;
            List<Integer> path = new ArrayList<>();
            int cur = start;
            while (state[cur] == 0) {
                state[cur] = 1;
                path.add(cur);
                cur = a[cur];
            }

            if (state[cur] == 1) {
                int idx = path.indexOf(cur);
                int minCost = Integer.MAX_VALUE;
                for (int i = idx; i < path.size(); i++) minCost = Math.min(minCost, c[path.get(i)]);
                total += minCost;
            }

            for (int room : path) state[room] = 2;
        }

        System.out.println(total);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> c(n + 1), a(n + 1);
    for (int i = 1; i <= n; i++) cin >> c[i];
    for (int i = 1; i <= n; i++) cin >> a[i];

    vector<int> state(n + 1, 0);
    long long total = 0;

    for (int start = 1; start <= n; start++) {
        if (state[start] != 0) continue;
        vector<int> path;
        int cur = start;
        while (state[cur] == 0) {
            state[cur] = 1;
            path.push_back(cur);
            cur = a[cur];
        }

        if (state[cur] == 1) {
            int idx = find(path.begin(), path.end(), cur) - path.begin();
            int minCost = INT_MAX;
            for (size_t i = idx; i < path.size(); i++) minCost = min(minCost, c[path[i]]);
            total += minCost;
        }

        for (int room : path) state[room] = 2;
    }

    cout << total << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since every room is visited and marked exactly once across the entire process, and the total combined length of every chain explored never exceeds the number of rooms, this approach already runs in the minimum possible time relative to the number of rooms.

> **Why There Is Nothing Left to Improve**
> 
> Every room is explored and finalized exactly once across the whole process, so the total work is already proportional to the number of rooms, which is the minimum possible relative to the size of the input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of trapped rooms) | O(2^n times n) | O(n) | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (functional graph cycle detection) | O(n) | O(n) | The expected answer, finding every cycle in a single linear pass. |

---

## 12. Key Takeaways

The core idea is that a graph where every node has exactly one outgoing connection always breaks down into a small number of cycles with trees feeding into them, and only those cycles ever actually need to be guarded.

### Common Mistakes

- Trying to trap every room instead of recognizing that only rooms on an actual cycle ever need a trap.
- Forgetting to properly distinguish between a room still being explored on the current chain and one already fully finished from an earlier chain, which is essential for correctly detecting a fresh cycle.
- Using recursion for the chain following step without care, which can cause stack overflow issues on very long chains for large n.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A room that points directly to itself | This forms its own one room cycle, and its own cost is simply added to the total. |
| Every room forming one single large cycle | Only the single cheapest room across the entire cycle needs to be trapped. |
| Many separate small cycles | Each one contributes its own cheapest room's cost independently to the total. |
| Long chains of rooms feeding into a cycle | These chains never need trapping directly, only the cycle they eventually feed into does. |

### Interview Tips

This problem is a strong test of recognizing the very specific structure created when every node has exactly one outgoing connection. Explaining clearly why only cycles matter, and how a single linear pass with simple state marking can find every cycle without any extra machinery, shows strong graph structure intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do all rooms need a trap, think about which rooms actually get visited more than once no matter how long you wait.  
> If they say how do you detect a cycle without extra data structures, think about what it means for a chain to loop back onto a room still marked as currently being explored.  
> If they say what if a room could point to zero or multiple next rooms instead of exactly one, think about how the guaranteed existence of cycles would change.

### Interview Follow up Questions

- How would you prove that every room's chain must eventually reach a cycle in a graph where every node has exactly one outgoing connection?
- How would the approach change if trap costs could also be negative, representing some kind of reward instead?
- What would change if the mouse could choose to move faster than one room per second?

### Pattern Connections

- Any problem involving a functional graph, where every node has exactly one outgoing connection, guaranteeing a specific structure of cycles with trees feeding into them.
- Cycle detection problems solved with simple three state marking instead of more complex algorithms.
- Problems where only a small, structurally guaranteed subset of elements actually needs direct attention, while everything else naturally funnels into it.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, visiting and finalizing every room exactly once while tracing chains and detecting cycles, using O(n) space for the state tracking and chain storage.

---

## 13. Final Summary

- Pattern: functional graph cycle detection, since every room has exactly one outgoing connection.
- Core Idea: only rooms lying on a repeating cycle ever need a trap, and the cheapest room on each distinct cycle is always enough, found using a single linear pass with simple state marking.
- Time: O(n) for the optimized method, O(2^n times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: a graph where every node has exactly one outgoing connection always resolves into a small number of cycles, and only those cycles actually need guarding.
- Interview Difficulty: intermediate, a clean example of exploiting a very specific and guaranteed graph structure.
- One line memory trick: everything eventually loops, so just trap the cheapest room on every loop.

---

# Practice in the code editor

## Problem

The university dormitory consists of n rooms, numbered from 1 to n, and a single mouse. The girls decided to set mouse traps in some rooms to get rid of it. Setting a trap in room i costs c_i burles.

The mouse never stops running. If it is in room i at second t, then at second t + 1 it is in room a_i, without visiting any other rooms in between (a_i = i means the mouse stays in room i forever). At second 0 the mouse can be in any room. If the mouse is ever in a room with a trap, including its starting room, it gets caught.

Since nobody knows where the mouse starts, find the minimal total amount of burles needed to set traps so that the mouse is guaranteed to be caught eventually, no matter which room it starts in.

Input format: The first line contains n. The second line contains n integers c_1, c_2, ..., c_n, the trap costs. The third line contains n integers a_1, a_2, ..., a_n, the room the mouse runs to from each room.

Output format: Print a single integer, the minimal total cost of traps.

## Examples

**Example 1**

```
Input:  n = 5, c = [1,2,3,2,10], a = [1,3,4,3,3]
Output: 3
```

Room 1 leads to itself, so it needs a trap (cost 1). Rooms 3 and 4 form a loop, and the cheaper of them is room 4 (cost 2). Rooms 2 and 5 lead into that loop. The total is 1 + 2 = 3.
**Example 2**

```
Input:  n = 4, c = [1,10,2,10], a = [2,4,2,2]
Output: 10
```

Every room eventually reaches the loop 2 -> 4 -> 2, so one trap in room 2 or room 4 is required, costing 10.
**Example 3**

```
Input:  n = 7, c = [1,1,1,1,1,1,1], a = [2,2,2,3,6,7,6]
Output: 2
```

There are two loops: room 2 alone and rooms 6 and 7. One trap in each, total 2.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= c_i <= 10^4`
- `1 <= a_i <= n`

## Hints

<details><summary>Hint 1</summary>

Every room has exactly one outgoing edge, so this is a functional graph: every path eventually enters a cycle.

</details>

<details><summary>Hint 2</summary>

Only rooms that lie ON a cycle need trapping; the cheapest room on each cycle is enough to guarantee capture for anyone who reaches it.

</details>

<details><summary>Hint 3</summary>

Use 3-state marking (unvisited / on current chain / finished) while tracing each unvisited room's chain to detect fresh cycles in O(n) total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> c(n + 1), a(n + 1);
    for (int i = 1; i <= n; i++) cin >> c[i];
    for (int i = 1; i <= n; i++) cin >> a[i];

    // Write your solution here.
    // Trace each unvisited room's chain; when it loops back onto the current chain, sum the cheapest room in that cycle.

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
        int[] c = new int[n + 1];
        for (int i = 1; i <= n; i++) c[i] = sc.nextInt();
        int[] a = new int[n + 1];
        for (int i = 1; i <= n; i++) a[i] = sc.nextInt();

        // Write your solution here.
        // Trace each unvisited room's chain; when it loops back onto the current chain, sum the cheapest room in that cycle.
    }
}

```

**python**

```python
def main():
    n = int(input())
    c = [0] + list(map(int, input().split()))
    a = [0] + list(map(int, input().split()))

    # Write your solution here.
    # Trace each unvisited room's chain; when it loops back onto the current chain, sum the cheapest room in that cycle.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const c = [0, ...lines[1].split(' ').map(Number)];
const a = [0, ...lines[2].split(' ').map(Number)];

// Write your solution here.
// Trace each unvisited room's chain; when it loops back onto the current chain, sum the cheapest room in that cycle.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 2 10
1 3 4 3 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
1 10 2 10
2 4 2 2
```

Expected output:

```
10
```
**Test 3**

Input:

```
7
1 1 1 1 1 1 1
2 2 2 3 6 7 6
```

Expected output:

```
2
```

