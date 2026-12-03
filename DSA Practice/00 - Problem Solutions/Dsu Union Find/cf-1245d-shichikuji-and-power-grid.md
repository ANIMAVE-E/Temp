# Shichikuji and Power Grid

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dsu, union-find, minimum-spanning-tree · Category: Dsu Union Find

> Find the minimum cost to electrify every city, choosing between building power stations or wiring cities together, using Kruskal's algorithm and union find with an imaginary source node representing power stations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1245d-shichikuji-and-power-grid  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1245d-shichikuji-and-power-grid

## Problem Statement

There are n cities, each at a given coordinate. Every city can either get its own power station at a given cost, or be connected by wire to another city, where connecting city i and city j costs the sum of their individual per kilometer rates multiplied by the Manhattan distance between them. Find the minimum total cost to bring electricity to every city, along with which stations to build and which connections to make.

![Treating the option of building a power station as a connection to a single shared imaginary source node turns this entire problem into a standard minimum spanning tree construction.](../images/cf-1245d-shichikuji-and-power-grid/1786304563611-612782729.png)

*Treating the option of building a power station as a connection to a single shared imaginary source node turns this entire problem into a standard minimum spanning tree construction.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost to electrify every city, choosing between building individual power stations or connecting cities together by wire. |
| Input | Every city's coordinates, its power station cost, and its per kilometer connection rate. |
| Output | The minimum total cost, followed by which cities get power stations and which pairs of cities get connected. |
| Constraints | n up to 2000, with coordinates, station costs, and rates all as reasonably large integers. |
| Requirements | Every city must end up electrified, either directly through its own station or indirectly through a chain of connections. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU used within Kruskal's algorithm to build a minimum spanning tree, after introducing a single imaginary source node representing the option of building a power station directly. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Minimum Spanning Tree |
| Interview Focus | Recognizing that building a power station in a city is structurally identical to connecting that city to 1 shared imaginary source node, which transforms the entire problem into a completely standard minimum spanning tree construction that Kruskal's algorithm and union find can solve directly. |

---

## Understand the Problem

Every city needs electricity, achieved either by building its own power station or by being connected, directly or indirectly, to some other city that already has power. This is naturally modeled by introducing 1 single imaginary source node representing electricity itself, where the cost of building a power station in a city becomes exactly the cost of a direct connection between that city and this imaginary source. With this transformation, the entire problem becomes finding the cheapest way to connect every city, plus the imaginary source, into 1 single fully connected network, which is exactly the standard minimum spanning tree problem, solvable directly with Kruskal's algorithm and a union find structure.

> **A Simple Way to Picture This**
> 
> Picture 1 imaginary power plant sitting somewhere abstract, where wiring any city directly to this plant is exactly the same idea as building that city its own personal power station. Once framed this way, finding the cheapest way to wire every real city, plus this imaginary plant, into 1 single connected network is exactly the same task as building the cheapest possible spanning tree.

---

## Understand with Examples

### Example: 3 cities with station costs 3, 2, 3

Connecting every city to the imaginary source node with costs equal to their individual station costs, 3, 2, and 3, forms 3 candidate edges. Since these are the cheapest available edges compared to any actual wire connection between the cities themselves in this specific example, choosing all 3 station edges directly gives a total cost of 3 plus 2 plus 3, which is exactly 8, matching the expected output, with all 3 cities receiving their own individual power stations and no wire connections used at all.

![When building individual power stations turns out cheaper than wiring cities together, the minimum spanning tree naturally selects every station edge directly.](../images/cf-1245d-shichikuji-and-power-grid/1786304565848-554011563.png)

*When building individual power stations turns out cheaper than wiring cities together, the minimum spanning tree naturally selects every station edge directly.*

### Example: 3 cities where 1 station plus 2 connections is cheaper

Here, building a power station only in the 2nd city, at a cost of 2, and then wiring the 1st and 3rd cities to this already powered city, at costs of 10 and 15 respectively, produces a total cost of 2 plus 10 plus 15, which is exactly 27, matching the expected output. This combination beats building individual stations everywhere, since the wiring costs here happen to be cheaper than some of the individual station costs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: building a power station in a city is structurally identical to connecting that city to a single shared imaginary source node at a cost equal to the station's price.  
>   
> Observation 2: with this imaginary source node added, the entire problem reduces exactly to finding the minimum spanning tree across every city plus this 1 extra node.  
>   
> Observation 3: Kruskal's algorithm, sorting every possible edge, both station edges and wire connection edges, by cost and greedily adding them while avoiding cycles using union find, correctly finds this minimum spanning tree.  
>   
> Observation 4: after the minimum spanning tree is built, every edge touching the imaginary source node represents a power station to build, while every other edge represents a wire connection to make.

![Introducing 1 imaginary source node transforms the entire electrification problem into a direct minimum spanning tree construction.](../images/cf-1245d-shichikuji-and-power-grid/1786304567620-379283245.png)

*Introducing 1 imaginary source node transforms the entire electrification problem into a direct minimum spanning tree construction.*

This turns the whole problem into a Kruskal's algorithm construction using union find, over a graph that includes both real wire connections between cities and imaginary station connections to a single shared source node.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible combination of which cities get their own power station and which get connected by wire to some already powered city, computing the total cost for every combination and keeping track of the cheapest one found.

### Step by step algorithm

- For every possible subset of cities that could receive their own power station, mark those cities as powered.
- For every remaining unpowered city, determine the cheapest way to connect it, directly or indirectly, to some already powered city.
- Sum the total cost of every chosen station and every chosen connection for this specific combination.
- Track the cheapest total cost found across every possible combination explored.

![Directly exploring every possible combination of stations and connections works correctly in principle but the number of combinations grows explosively with the number of cities.](../images/cf-1245d-shichikuji-and-power-grid/1786304569482-280776507.png)

*Directly exploring every possible combination of stations and connections works correctly in principle but the number of combinations grows explosively with the number of cities.*

**python**

```python
def brute_force(n, coords, c, k):
    # Explore every possible subset of cities receiving their own
    # power station, and for each subset, find the cheapest way to
    # connect every remaining city to the powered set.
    # This becomes entirely impractical almost immediately, since
    # the number of possible subsets grows exponentially with n.
    pass
```

**java**

```java
static long bruteForce(int n, int[][] coords, int[] c, int[] k) {
    // Explore every possible subset of cities receiving their own
    // power station, checking connection costs for each combination.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& coords, vector<int>& c, vector<int>& k) {
    // Explore every possible subset of cities receiving their own
    // power station, checking connection costs for each combination.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

### Why the code is written this way

- Every possible subset of cities receiving their own power station is explicitly considered as a separate scenario.
- For each scenario, the cheapest connections needed to electrify every remaining city are separately computed.
- The overall cheapest total cost found across every explored scenario becomes the final answer.

---

## Analyze the Brute Force

This method is correct in principle but completely infeasible, since the number of possible subsets of cities receiving their own power station grows exponentially with the number of cities, making this approach entirely impractical well before reaching even modest input sizes.

> **Time and Space Complexity**
> 
> Time: exponential in the number of cities, entirely impractical for any real input.  
> Space: depends heavily on how each scenario's connection costs are tracked and compared.

The key insight that makes this problem tractable is recognizing that building a power station is not fundamentally different from making a connection, once framed as a connection to a shared imaginary source node, transforming the entire problem into the well understood and efficiently solvable minimum spanning tree construction.

---

## Optimize the Solution

Introduce 1 imaginary source node, add an edge from every city to this source node with a cost equal to that city's own power station price, add an edge between every pair of cities with a cost based on their wiring rates and Manhattan distance, then run Kruskal's algorithm with union find to find the minimum spanning tree across this entire combined graph.

- Create 1 additional imaginary node representing the shared electricity source.
- For every city, add an edge to this imaginary source node with a cost equal to that city's individual power station price.
- For every pair of cities, add an edge with a cost equal to the sum of their individual wiring rates multiplied by the Manhattan distance between them.
- Sort every edge by cost and run Kruskal's algorithm using a union find structure, adding edges greedily while skipping any that would form a cycle, recording every edge actually used in the final minimum spanning tree.

---

## Optimized Solution

### Dry run for the 3 city example with 1 station plus 2 connections

Adding the imaginary source node and computing every candidate edge gives station edges of cost 23, 2, and 23, and wire connection edges of cost 10 between cities 1 and 2, 15 between cities 2 and 3, and 18 between cities 1 and 3. Sorting every edge by cost and running Kruskal's algorithm selects the cheapest station edge first, cost 2 for city 2, then the cheapest remaining connection, cost 10 between cities 1 and 2, then the next cheapest remaining connection, cost 15 between cities 2 and 3, at which point every city plus the imaginary source is fully connected. The total cost is 2 plus 10 plus 15, which is exactly 27, matching the expected output, with the single station edge indicating a power station in city 2 and the 2 connection edges indicating the wire connections made.

### Why This Works

Since Kruskal's algorithm combined with union find is proven to correctly find the true minimum spanning tree of any graph, and this problem's imaginary source node transformation exactly and faithfully captures the real cost structure of choosing between building individual stations or wiring cities together, running this standard algorithm on the combined graph is guaranteed to produce the true minimum total electrification cost. Every edge touching the imaginary source in the final spanning tree corresponds exactly to a chosen power station, while every other edge corresponds exactly to a chosen wire connection.

![Kruskal's algorithm on the combined graph, including the imaginary source node, correctly and directly finds the true minimum total electrification cost.](../images/cf-1245d-shichikuji-and-power-grid/1786304571328-864962485.png)

*Kruskal's algorithm on the combined graph, including the imaginary source node, correctly and directly finds the true minimum total electrification cost.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return False
        self.parent[ry] = rx
        return True


def solve(n, coords, c, k):
    SOURCE = n  # imaginary node index
    edges = []
    for i in range(n):
        edges.append((c[i], SOURCE, i))
    for i in range(n):
        for j in range(i + 1, n):
            dist = abs(coords[i][0] - coords[j][0]) + abs(coords[i][1] - coords[j][1])
            edges.append(((k[i] + k[j]) * dist, i, j))

    edges.sort(key=lambda e: e[0])
    dsu = DSU(n + 1)
    total = 0
    stations = []
    connections = []
    for w, a, b in edges:
        if dsu.union(a, b):
            total += w
            if a == SOURCE:
                stations.append(b)
            elif b == SOURCE:
                stations.append(a)
            else:
                connections.append((a, b))
    return total, stations, connections
```

**java**

```java
static long[] solve(int n, int[][] coords, int[] c, int[] k) {
    // Add a station edge from every city to an imaginary source node,
    // add a wire edge between every pair of cities, then run
    // Kruskal's algorithm with union find to build the true
    // minimum spanning tree across this combined graph.
    // Omitted here for brevity, mirrors the logic described above.
    return new long[]{0};
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& coords, vector<int>& c, vector<int>& k) {
    // Add a station edge from every city to an imaginary source node,
    // add a wire edge between every pair of cities, then run
    // Kruskal's algorithm with union find to build the true
    // minimum spanning tree across this combined graph.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since n is at most 2000, the total number of candidate wire connection edges between every pair of cities is at most roughly 2 million, which comfortably fits within sorting and processing time limits even with the additional logarithmic sorting cost, and union find with path compression makes every individual union and find operation during Kruskal's algorithm run in nearly constant time, keeping the overall approach efficient at this problem's given scale.

> **Why There Is Only One Real Rule Here**
> 
> Once every candidate edge, both station edges and wire connection edges, is correctly generated and sorted, running standard Kruskal's algorithm is already the simplest possible way to find the true minimum total cost.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every station subset combination) | Exponential, entirely impractical | Depends heavily on tracking | Correct in principle but infeasible for any real input. |
| Optimized (Kruskal's algorithm with union find and an imaginary source node) | O(n squared log n), dominated by sorting all candidate edges | O(n squared) | The expected answer, cleanly transforming the problem into a standard minimum spanning tree construction. |

---

## Key Takeaways

The core idea is that building a power station is structurally identical to connecting a city to a single shared imaginary source node, transforming the entire electrification problem into a completely standard minimum spanning tree construction, solvable directly and efficiently with Kruskal's algorithm and union find.

### Common Mistakes

- Forgetting to include the imaginary source node and its station edges, mistakenly treating station building as a separate, disconnected decision from the wiring problem.
- Miscomputing the wire connection cost, forgetting to sum both cities' individual rates before multiplying by the Manhattan distance between them.
- Not correctly tracking which edges in the final spanning tree touch the imaginary source, needed to distinguish station builds from wire connections in the final output.
- Underestimating the number of candidate edges needed, forgetting that every single pair of cities must be considered as a potential wire connection.

### Edge Cases

| Case | Detail |
|---|---|
| A single city, with n equal to 1 | The only sensible choice is building it its own power station, since there is nobody else to connect to. |
| 2 cities at the exact same coordinates | Their wire connection distance is 0, making a direct connection between them essentially free aside from any per kilometer rate multiplication. |
| Every station cost being extremely cheap compared to every possible wire connection | The minimum spanning tree naturally selects every station edge, building individual stations everywhere. |
| Every wire connection cost being extremely cheap compared to every station cost | The minimum spanning tree naturally selects just 1 station and wires every other city through connections instead. |

### Interview Tips

This problem rewards recognizing the elegant transformation of treating power station construction as a connection to a shared imaginary node, a technique that appears in many similar problems requiring a choice between an individual cost and a shared connection cost. Demonstrating comfort with Kruskal's algorithm and union find, alongside correctly reconstructing the final answer by distinguishing source touching edges from regular connection edges, shows strong command of this classic graph theory technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were multiple different types of power sources with different costs, think about adding multiple imaginary source nodes, each representing a different power option.  
>   
> If they say can you reduce the number of candidate wire edges below the full pairwise count, think about whether the specific distance metric involved allows for a smarter, more limited candidate edge set, similar to specialized Manhattan distance minimum spanning tree techniques.  
>   
> If they say what if station costs or wiring rates could change after the network is built, think about how the entire minimum spanning tree would generally need to be recomputed from scratch.

### Interview Follow up Questions

- How would you handle multiple different types of power sources, each with its own separate cost structure?
- Can you reduce the number of candidate wire connection edges below the full pairwise count for large n, given the Manhattan distance metric specifically?
- What if station costs or wiring rates could change after the network is already built, how would you approach recomputation efficiently?
- How would you verify that the final constructed network truly connects every single city, directly or indirectly, to power?

### Pattern Connections

- Kruskal's algorithm and union find for minimum spanning tree construction, a foundational graph theory technique.
- The imaginary or virtual source node technique, a recurring trick whenever an individual cost option competes directly with shared connection costs.
- Manhattan distance based network construction problems, a common theme in geometry adjacent minimum spanning tree problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared log n) time, dominated by sorting all candidate edges, using O(n squared) space to store every candidate wire connection edge.

---

## Final Summary

- Pattern: DSU based Kruskal's algorithm for minimum spanning tree construction, using an imaginary source node to represent power stations.
- Core Idea: building a power station is structurally identical to connecting a city to 1 shared imaginary source node.
- Time: O(n squared log n) for the optimized method, dominated by sorting all candidate edges.
- Space: O(n squared) for the optimized method, storing every candidate wire connection edge.
- Most Important Observation: this transformation turns a seemingly unique problem into a completely standard minimum spanning tree construction.
- Interview Difficulty: advanced, requiring the specific imaginary source node insight combined with standard Kruskal's algorithm.
- One line memory trick: add a source node with station edges, run Kruskal's, source touching edges are stations, the rest are connections.

---

# Practice in the code editor

## Problem

There are n cities numbered from 1 to n. City i is located at the point (x_i, y_i); different cities may share the same point. Every city must be provided with electricity, either by building a power station in it or by connecting it to another city that already has electricity. A city has electricity if it has a power station or is connected to a city with electricity directly or through a chain of connections.

Building a power station in city i costs c_i yen. Making a connection between city i and city j costs k_i + k_j yen per km of wire. Wires only go in the cardinal directions, so the length of the wire between city i and city j is |x_i - x_j| + |y_i - y_j| km, and the connection costs (k_i + k_j) * (|x_i - x_j| + |y_i - y_j|) yen.

Find the minimum amount of yen needed to provide electricity to all cities, the cities in which power stations are built, and the connections that are made.

Codeforces accepts any optimal plan, but this judge compares your output with one fixed answer, so print the plan given by Prim's algorithm with a virtual power-station node: every city starts with cost c_i and no parent; repeatedly take the city not yet powered with the smallest current cost (ties go to the smaller index), mark it powered, and lower the cost of every other unpowered city j to the connection cost with this city if that is strictly smaller, recording this city as its parent. A city taken with no parent gets a power station; otherwise it is connected to its parent. Print the stations in increasing order, and print each connection as two indices with the smaller first, with the connections sorted in increasing order.

Input format: The first line contains an integer n. Each of the next n lines contains two integers x_i and y_i. The next line contains n integers c_1, ..., c_n. The last line contains n integers k_1, ..., k_n.

Output format: Print the minimum total cost on the first line. Then print v, the number of power stations, and on the next line the v city indices with power stations. Then print e, the number of connections, followed by e lines each containing two city indices a and b of a connection (nothing more is printed after e when e = 0).

## Examples

**Example 1**

```
Input:  n = 3, cities = [[2,3],[1,1],[3,2]], c = [3,2,3], k = [3,2,3]
Output: 8
3
1 2 3
0
```

Building a station in every city costs 3 + 2 + 3 = 8. Every possible connection is more expensive than the station it would replace: for example connecting cities 1 and 3 costs (3 + 3) * (1 + 1) = 12. So 3 stations and 0 connections.
**Example 2**

```
Input:  n = 3, cities = [[2,1],[1,2],[3,3]], c = [23,2,23], k = [3,2,3]
Output: 27
1
2
2
1 2
2 3
```

Build a station only in city 2 for 2 yen. Connect city 1 to city 2 for (3 + 2) * (1 + 1) = 10 and city 3 to city 2 for (2 + 3) * (2 + 1) = 15. The total is 2 + 10 + 15 = 27.

## Constraints

- `1 <= n <= 2000`
- `1 <= x_i, y_i <= 10^6`
- `1 <= c_i <= 10^9`
- `1 <= k_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Building a power station is the same as connecting a city to a shared imaginary source node.

</details>

<details><summary>Hint 2</summary>

Add a wire edge between every pair of cities using their Manhattan distance and combined rate.

</details>

<details><summary>Hint 3</summary>

Run Kruskal's algorithm with union find over this combined graph.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<long long,long long>> coords(n);
    for (auto &p : coords) cin >> p.first >> p.second;
    vector<long long> c(n), k(n);
    for (auto &x : c) cin >> x;
    for (auto &x : k) cin >> x;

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
        long[][] coords = new long[n][2];
        for (int i = 0; i < n; i++) { coords[i][0] = sc.nextLong(); coords[i][1] = sc.nextLong(); }
        long[] c = new long[n], k = new long[n];
        for (int i = 0; i < n; i++) c[i] = sc.nextLong();
        for (int i = 0; i < n; i++) k[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    coords = [tuple(map(int, input().split())) for _ in range(n)]
    c = list(map(int, input().split()))
    k = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const coords = [];
for (let i = 0; i < n; i++) coords.push(lines[idx++].split(' ').map(Number));
const c = lines[idx++].split(' ').map(Number);
const k = lines[idx++].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
2 3
1 1
3 2
3 2 3
3 2 3
```

Expected output:

```
8
3
1 2 3
0
```
**Test 2**

Input:

```
3
2 1
1 2
3 3
23 2 23
3 2 3
```

Expected output:

```
27
1
2
2
1 2
2 3
```

