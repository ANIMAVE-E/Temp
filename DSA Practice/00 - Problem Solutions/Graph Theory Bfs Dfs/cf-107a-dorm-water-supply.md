# Dorm Water Supply

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, simulation · Category: Graph Theory Bfs Dfs

> Find every tank-to-tap pair and its maximum safe water flow in a pipe network where each house has at most one outgoing and one incoming pipe, using direct chain following.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-107a-dorm-water-supply  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-107a-dorm-water-supply

## Problem Statement

A dorm has a given number of houses connected by directed water pipes, each with a given diameter, where every house has at most 1 outgoing pipe and at most 1 incoming pipe. A tank must be installed at every house with an outgoing pipe but no incoming pipe, and a tap must be installed at every house with an incoming pipe but no outgoing pipe. For every tank, find the corresponding tap it eventually connects to and the maximum amount of water that can safely flow along that entire connected path.

![Since every house has at most 1 incoming and 1 outgoing pipe, the whole network breaks apart into simple chains running from a tank house to a tap house.](../images/cf-107a-dorm-water-supply/1786346446510-903136475.png)

*Since every house has at most 1 incoming and 1 outgoing pipe, the whole network breaks apart into simple chains running from a tank house to a tap house.*

| Field | Detail |
|---|---|
| Problem Summary | For every tank house, find its corresponding tap house and the maximum safe water flow along the connecting chain of pipes. |
| Input | The number of houses, the number of pipes, and each pipe's source house, destination house, and diameter. |
| Output | The number of tank to tap pairs, followed by each pair's houses and maximum safe flow, ordered by increasing tank house. |
| Constraints | Up to 1000 houses and up to 1000 pipes, with every house having at most 1 outgoing pipe and at most 1 incoming pipe. |
| Requirements | A tank is a house with an outgoing pipe but no incoming pipe, and a tap is a house with an incoming pipe but no outgoing pipe. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Simple chain following through direct pointer traversal, since the restriction of at most 1 incoming and 1 outgoing pipe per house guarantees the entire network decomposes into disjoint straight line chains and cycles, requiring no general graph search machinery at all. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Simulation |
| Interview Focus | Recognizing that since every house has at most 1 outgoing and 1 incoming pipe, the entire pipe network is guaranteed to decompose into a collection of simple, non branching chains and closed cycles, letting every tank to tap chain be traced directly by repeatedly following each house's single outgoing pipe while tracking the minimum diameter encountered, with any closed cycle automatically excluded since every house within it always has both an incoming and an outgoing pipe. |

---

## Understand the Problem

Since every house has at most 1 outgoing pipe and at most 1 incoming pipe, following the pipe network from any given starting house never involves any branching decision at all, meaning every house belongs to either a simple, non branching straight line chain or a closed cycle with no beginning or end. A tank house, having an outgoing pipe but no incoming pipe, must sit at the very beginning of 1 of these straight line chains, and following its outgoing pipe repeatedly, always tracking the smallest diameter seen along the way, eventually reaches a tap house with an incoming pipe but no outgoing pipe, marking the natural end of that particular chain.

> **A Simple Way to Picture This**
> 
> Picture every house connected by pipes forming either 1 long straight garden hose stretching from a starting spigot to a final nozzle, or a closed loop with no clear beginning at all. Every tank marks the very start of 1 of these straight hoses, and simply following it along, always noting the narrowest section encountered, leads directly to its corresponding tap.

---

## Understand with Examples

### Example: 3 houses with pipes 1 to 2 of diameter 10 and 2 to 3 of diameter 20

House 1 has an outgoing pipe but no incoming pipe, making it a tank. Following its outgoing pipe leads to house 2, then continuing along house 2's own outgoing pipe leads to house 3, which has no further outgoing pipe, making it the corresponding tap. Tracking the smallest diameter encountered along this entire chain, 10 and then 20, gives a maximum safe flow of exactly 10, matching the expected result.

![Following a tank house's outgoing pipe repeatedly, always tracking the smallest diameter encountered, directly traces the entire chain down to its corresponding tap.](../images/cf-107a-dorm-water-supply/1786346448442-767069907.png)

*Following a tank house's outgoing pipe repeatedly, always tracking the smallest diameter encountered, directly traces the entire chain down to its corresponding tap.*

### Example: 3 houses connected in a closed loop with pipes 1 to 2, 2 to 3, and 3 to 1

Every single house in this arrangement has both an incoming pipe and an outgoing pipe, meaning none of them qualify as either a tank or a tap, correctly resulting in 0 total tank to tap pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every house has at most 1 outgoing and 1 incoming pipe, there is never any branching choice to make while following the pipe network from any starting point.  
>   
> Observation 2: this guarantees the entire network decomposes cleanly into disjoint simple straight line chains and closed cycles, with no other possible structure.  
>   
> Observation 3: a tank house, identified as having an outgoing pipe but no incoming pipe, always marks the very beginning of exactly 1 straight line chain.  
>   
> Observation 4: repeatedly following a tank house's single outgoing pipe, tracking the minimum diameter seen along the way, always terminates exactly at that chain's corresponding tap house, identified by having no further outgoing pipe.  
>   
> Observation 5: any house belonging to a closed cycle instead always has both an incoming and an outgoing pipe, automatically excluding it from ever being considered a tank or a tap.

![The guaranteed absence of branching means every tank to tap chain can be traced directly through simple pointer following, with closed cycles automatically excluded.](../images/cf-107a-dorm-water-supply/1786346450005-163825563.png)

*The guaranteed absence of branching means every tank to tap chain can be traced directly through simple pointer following, with closed cycles automatically excluded.*

This turns the problem into identifying every tank house directly from the given pipe connections, then tracing each 1 forward through its chain of outgoing pipes while tracking the minimum diameter, until the corresponding tap house is reached.

---

## Brute Force Solution

A more roundabout way to solve this is to build a full graph representation of every pipe connection and run a standard graph traversal algorithm such as depth first search from every identified tank house.

### Step by step algorithm

- Build an adjacency structure representing every given pipe, including its diameter.
- Identify every tank house by checking for an outgoing pipe with no incoming pipe.
- For every identified tank house, run a standard depth first search or breadth first search, tracking the minimum diameter encountered until a house with no further outgoing pipe is reached.
- Collect every resulting tank to tap pair along with its computed minimum diameter, then sort the results by increasing tank house.

![Building a full graph structure and running a standard traversal algorithm for every tank house works correctly but performs unnecessary extra bookkeeping given the guaranteed absence of any branching in the network.](../images/cf-107a-dorm-water-supply/1786346451625-61877677.png)

*Building a full graph structure and running a standard traversal algorithm for every tank house works correctly but performs unnecessary extra bookkeeping given the guaranteed absence of any branching in the network.*

**python**

```python
def brute_force(n, pipes):
    adj = {}
    has_incoming = set()
    for a, b, d in pipes:
        adj[a] = (b, d)
        has_incoming.add(b)

    results = []
    for start in range(1, n + 1):
        if start in has_incoming or start not in adj:
            continue
        stack = [(start, float('inf'))]
        cur, min_d = start, float('inf')
        while cur in adj:
            nxt, d = adj[cur]
            min_d = min(min_d, d)
            cur = nxt
        results.append((start, cur, min_d))
    return results
```

**java**

```java
static List<int[]> bruteForce(int n, int[][] pipes) {
    // Build a full graph structure and traverse from every
    // identified tank house using a standard search.
    // Omitted here for brevity, mirrors the approach above.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<array<int,3>> bruteForce(int n, vector<array<int,3>>& pipes) {
    // Build a full graph structure and traverse from every
    // identified tank house using a standard search.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- A full adjacency structure is built to represent every given pipe and its diameter.
- Every house is checked to determine whether it qualifies as a tank based on its incoming and outgoing pipe status.
- A traversal from every identified tank house follows the chain forward, tracking the minimum diameter until the corresponding tap is reached.

---

## Analyze the Brute Force

This method is correct and runs efficiently enough given this problem's small constraints, but it performs unnecessary extra bookkeeping, treating the network as if general branching traversal were needed, when the guaranteed structure already ensures each chain can be followed directly with simple pointer following.

> **Time and Space Complexity**
> 
> Time: O(house count plus pipe count), from the traversal itself.  
> Space: O(house count plus pipe count) for the adjacency structure.

Since every house has at most 1 outgoing pipe, there is no need to build a full graph structure or use general purpose traversal machinery designed for branching graphs.

---

## Optimize the Solution

Directly identify every tank house from the given pipe connections, then trace each 1 forward through its single outgoing pipe at every step, tracking the minimum diameter encountered, until reaching the corresponding tap house.

- Record every pipe's outgoing destination and diameter directly indexed by its source house.
- Record every house that has at least 1 incoming pipe.
- For every house with an outgoing pipe but no incoming pipe, repeatedly follow its outgoing pipe, tracking the minimum diameter seen, until reaching a house with no further outgoing pipe.
- Collect every resulting tank to tap pair along with its minimum diameter, already naturally ordered by increasing tank house.

---

## Optimized Solution

### Dry run for 4 houses with pipes 1 to 2 of diameter 60 and 3 to 4 of diameter 50

House 1 has an outgoing pipe and no incoming pipe, making it a tank. Following its single outgoing pipe leads directly to house 2, which has no further outgoing pipe, making it the tap, with a minimum diameter of exactly 60 along this short chain. Similarly, house 3 is identified as a separate tank, leading directly to house 4 as its tap, with a minimum diameter of exactly 50, giving the 2 completely independent tank to tap pairs matching the expected result.

### Why This Works

Since every house is guaranteed to have at most 1 outgoing pipe, following a tank house's chain of outgoing pipes never involves any ambiguity or branching, meaning the traced path always corresponds exactly to the unique sequence of houses reachable from that specific tank. Tracking the minimum diameter along this single deterministic path correctly identifies the maximum amount of water that can safely flow through the entire chain, since the narrowest pipe anywhere along the path always limits the overall safe flow.

![Following each tank house's single deterministic chain of outgoing pipes correctly and directly identifies its corresponding tap and the maximum safe flow along the way.](../images/cf-107a-dorm-water-supply/1786346453269-742423365.png)

*Following each tank house's single deterministic chain of outgoing pipes correctly and directly identifies its corresponding tap and the maximum safe flow along the way.*

### Code walkthrough

**python**

```python
def solve(n, pipes):
    out_edge = {}
    has_incoming = set()
    for a, b, d in pipes:
        out_edge[a] = (b, d)
        has_incoming.add(b)

    results = []
    for start in range(1, n + 1):
        if start in has_incoming or start not in out_edge:
            continue
        current = start
        min_diameter = float('inf')
        while current in out_edge:
            nxt, d = out_edge[current]
            min_diameter = min(min_diameter, d)
            current = nxt
        results.append((start, current, min_diameter))

    return results
```

**java**

```java
static List<int[]> solve(int n, int[][] pipes) {
    Map<Integer, int[]> outEdge = new HashMap<>();
    Set<Integer> hasIncoming = new HashSet<>();
    for (int[] p : pipes) {
        outEdge.put(p[0], new int[]{p[1], p[2]});
        hasIncoming.add(p[1]);
    }

    List<int[]> results = new ArrayList<>();
    for (int start = 1; start <= n; start++) {
        if (hasIncoming.contains(start) || !outEdge.containsKey(start)) continue;
        int current = start;
        int minDiameter = Integer.MAX_VALUE;
        while (outEdge.containsKey(current)) {
            int[] next = outEdge.get(current);
            minDiameter = Math.min(minDiameter, next[1]);
            current = next[0];
        }
        results.add(new int[]{start, current, minDiameter});
    }
    return results;
}
```

**cpp**

```cpp
vector<array<int,3>> solve(int n, vector<array<int,3>>& pipes) {
    unordered_map<int, pair<int,int>> outEdge;
    unordered_set<int> hasIncoming;
    for (auto& p : pipes) {
        outEdge[p[0]] = {p[1], p[2]};
        hasIncoming.insert(p[1]);
    }

    vector<array<int,3>> results;
    for (int start = 1; start <= n; start++) {
        if (hasIncoming.count(start) || !outEdge.count(start)) continue;
        int current = start;
        int minDiameter = INT_MAX;
        while (outEdge.count(current)) {
            auto [nxt, d] = outEdge[current];
            minDiameter = min(minDiameter, d);
            current = nxt;
        }
        results.push_back({start, current, minDiameter});
    }
    return results;
}
```

---

## Further Optimization (If Possible)

Since every house is visited at most once across every chain traced in total, this approach already runs in time directly proportional to the number of houses plus the number of pipes, matching the theoretical lower bound since every house and pipe must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every tank house is correctly identified and its single deterministic chain of outgoing pipes is directly followed, this is already the simplest and fastest possible way to find every tank to tap pair and its maximum safe flow.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build a full graph and traverse from every tank) | O(house count plus pipe count) | O(house count plus pipe count) | Correct but performs unnecessary extra bookkeeping given the guaranteed lack of branching. |
| Optimized (direct chain following from every tank) | O(house count plus pipe count) | O(house count plus pipe count) | The expected answer, directly exploiting the guaranteed absence of any branching. |

---

## Key Takeaways

The core idea is that the guarantee of at most 1 outgoing and 1 incoming pipe per house forces the entire network into simple, non branching chains and closed cycles, letting every tank to tap chain be traced directly through simple pointer following while tracking the minimum diameter encountered.

### Common Mistakes

- Forgetting to exclude houses belonging to a closed cycle, since every house within a cycle always has both an incoming and an outgoing pipe, disqualifying it from being a tank or a tap.
- Building an unnecessary full graph structure and running a general traversal algorithm when direct chain following already suffices given the guaranteed lack of branching.
- Forgetting to track the minimum diameter correctly across the entire chain, rather than only considering the first or last pipe encountered.
- Forgetting to output the resulting tank to tap pairs ordered by increasing tank house, as explicitly required.

### Edge Cases

| Case | Detail |
|---|---|
| A house with no pipes connected to it at all | Correctly excluded from being either a tank or a tap, since it has no outgoing pipe. |
| An entire closed cycle with no beginning or end | Correctly excluded entirely, since every house within it has both an incoming and an outgoing pipe. |
| A chain of length exactly 1, directly connecting a single tank to a single tap | Correctly handled, giving that single pipe's own diameter as the maximum safe flow. |
| Multiple completely independent chains present simultaneously | Correctly handled, since each chain is traced entirely independently from its own tank house. |

### Interview Tips

This problem rewards recognizing that a strong structural guarantee, at most 1 incoming and 1 outgoing connection per node, dramatically simplifies what initially looks like a general graph traversal problem into simple, direct chain following. Clearly explaining why closed cycles are automatically and correctly excluded, without needing any special case handling, demonstrates a clean understanding of the underlying structural guarantee.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a house could have multiple outgoing or incoming pipes instead of just 1 each, think about how the clean chain decomposition would be lost entirely, requiring a proper general graph traversal algorithm instead.  
>   
> If they say can you also detect and report information about the closed cycles themselves, think about how a simple visited marking during the chain tracing process would naturally reveal which houses were never visited, indicating they belong to a cycle instead.  
>   
> If they say what if pipe diameters could also be negative or represent some other constraint entirely, think about how the minimum tracking logic itself would need to be reconsidered under that different constraint semantics.

### Interview Follow up Questions

- How would this approach need to change if a house could have multiple outgoing or incoming pipes instead of just 1 each?
- Can you also detect and report which houses belong to a closed cycle rather than a simple chain?
- What would happen to this approach if pipe diameters represented some different constraint instead of a simple maximum flow limit?
- Why does a closed cycle never produce any tank or tap houses under the given definitions?

### Pattern Connections

- Simple chain decomposition, a recurring simplification whenever a strong structural guarantee, such as at most 1 outgoing and 1 incoming connection, eliminates the need for general graph traversal.
- Minimum along a path tracking, a foundational technique whenever a path's overall capacity or safety is limited by its single weakest link.
- Direct pointer following as a graph traversal substitute, a broadly applicable technique whenever a graph's structure guarantees no branching decisions are ever required.

> **Complexity Summary**
> 
> The optimized method runs in O(house count plus pipe count) time using direct chain following, with O(house count plus pipe count) additional space for the pipe lookup structures.

---

## Final Summary

- Pattern: simple chain following through direct pointer traversal, exploiting the guaranteed absence of branching.
- Core Idea: every tank house's chain of single outgoing pipes can be followed directly, tracking the minimum diameter, until its corresponding tap house is reached.
- Time: O(house count plus pipe count) for both the optimized direct approach and the equivalent brute force traversal, though the optimized version avoids unnecessary graph construction.
- Space: O(house count plus pipe count) for the pipe lookup structures in both approaches.
- Most Important Observation: closed cycles are automatically excluded from ever producing a tank or tap, since every house within 1 always has both an incoming and outgoing pipe.
- Interview Difficulty: beginner, a clean introduction to recognizing when a strong structural guarantee simplifies away the need for general graph traversal.
- One line memory trick: follow each tank house's single outgoing pipe chain, tracking the minimum diameter, until reaching its corresponding tap.

---

# Practice in the code editor

## Problem

The dorm houses are numbered from 1 to n. Underground water pipes connect the houses. Each pipe has a direction (water can flow only in that direction) and a diameter (the maximal amount of water it can handle). Every house has at most one pipe going into it and at most one pipe going out of it.

For every house with an outgoing pipe and without an incoming pipe, a water tank must be installed there. For every house with an incoming pipe and without an outgoing pipe, a water tap must be installed there. Each tank conveys water along its chain of pipes to exactly one tap house. Houses without any pipe, and houses on closed loops of pipes, get neither a tank nor a tap.

To keep the pipes from bursting, the amount of water a tank conveys must not exceed the diameter of any pipe on the way from the tank to its tap. For every tank, find its tap and the maximal amount of water that can be safely conveyed, which is the smallest diameter along the chain.

Input format: The first line contains two integers n and p, the number of houses and the number of pipes. Each of the next p lines contains three integers a_i, b_i and d_i: a pipe of diameter d_i that carries water from house a_i to house b_i.

Output format: On the first line print t, the number of tank and tap pairs. Then print t lines, each with three integers: the tank house, the tap house and the maximal safe amount of water. Print the lines in increasing order of the tank house.

## Examples

**Example 1**

```
Input:  n = 3, pipes = [[1,2,10],[2,3,20]]
Output: 1
1 3 10
```

House 1 has only an outgoing pipe and house 3 has only an incoming pipe. The chain 1 -> 2 -> 3 has diameters 10 and 20, so at most 10 units can flow.
**Example 2**

```
Input:  n = 3, pipes = [[1,2,20],[2,3,10],[3,1,5]]
Output: 0
```

The pipes form a loop, so every house has both an incoming and an outgoing pipe. There are no tanks and no taps.
**Example 3**

```
Input:  n = 4, pipes = [[1,2,60],[3,4,50]]
Output: 2
1 2 60
3 4 50
```

There are two separate chains: tank 1 to tap 2 with diameter 60, and tank 3 to tap 4 with diameter 50.

## Constraints

- `1 <= n <= 1000`
- `0 <= p <= n`
- `1 <= a_i, b_i <= n, a_i != b_i`
- `1 <= d_i <= 10^6`
- `Each house has at most one incoming and at most one outgoing pipe`

## Hints

<details><summary>Hint 1</summary>

Every house has at most one outgoing and one incoming pipe, so no branching ever occurs.

</details>

<details><summary>Hint 2</summary>

A tank is a house with an outgoing pipe but no incoming pipe.

</details>

<details><summary>Hint 3</summary>

Follow each tank's chain of outgoing pipes, tracking the minimum diameter, to find its tap.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, p;
    cin >> n >> p;
    vector<array<int,3>> pipes(p);
    for (auto &e : pipes) cin >> e[0] >> e[1] >> e[2];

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
        int n = sc.nextInt(), p = sc.nextInt();
        int[][] pipes = new int[p][3];
        for (int i = 0; i < p; i++) {
            pipes[i][0] = sc.nextInt();
            pipes[i][1] = sc.nextInt();
            pipes[i][2] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, p = map(int, input().split())
    pipes = [tuple(map(int, input().split())) for _ in range(p)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, p] = lines[0].split(' ').map(Number);
const pipes = [];
for (let i = 1; i <= p; i++) pipes.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 2
1 2 10
2 3 20
```

Expected output:

```
1
1 3 10
```
**Test 2**

Input:

```
3 3
1 2 20
2 3 10
3 1 5
```

Expected output:

```
0
```
**Test 3**

Input:

```
4 2
1 2 60
3 4 50
```

Expected output:

```
2
1 2 60
3 4 50
```

