# Mike and Shortcuts

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, bfs, shortest-paths · Category: Graph Theory Bfs Dfs

> Find the minimum energy to reach every intersection from intersection 1, using unweighted BFS over a simplified graph of immediate neighbors plus one shortcut per intersection.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-689b-mike-and-shortcuts  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-689b-mike-and-shortcuts

## Problem Statement

A city has a given number of intersections numbered in a line, and walking directly between any 2 intersections costs energy equal to the absolute difference between their numbers. Additionally, exactly 1 special shortcut starts at every intersection, allowing a 1 way jump directly to a specific other intersection for a fixed cost of exactly 1 unit of energy, regardless of the actual numeric distance between them. Starting from intersection 1, find the minimum total energy required to reach every single intersection.

![Every intersection connects to its immediate numeric neighbors at unit cost, plus 1 special one way shortcut also costing exactly 1 unit of energy.](../images/cf-689b-mike-and-shortcuts/1786347022311-57990637.png)

*Every intersection connects to its immediate numeric neighbors at unit cost, plus 1 special one way shortcut also costing exactly 1 unit of energy.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum energy needed to travel from intersection 1 to every other intersection, using both regular walking and special one way shortcuts. |
| Input | The number of intersections and the destination of every intersection's own special shortcut. |
| Output | The minimum energy required to reach every intersection from intersection 1. |
| Constraints | Up to 2e5 intersections, with every shortcut destination guaranteed to be at least as large as its own starting intersection. |
| Requirements | Regular walking between any 2 intersections costs their absolute numeric difference, while every shortcut always costs exactly 1 unit regardless of distance, and only works in 1 fixed direction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Unweighted shortest path search using breadth first search, exploiting the fact that walking directly between any 2 distant intersections is never actually more efficient than taking that same total distance in single unit steps, meaning only immediate numeric neighbors and the 1 special shortcut per intersection ever need to be considered as graph connections. |
| Difficulty | Intermediate |
| Tags | Graph Theory, BFS, Shortest Paths |
| Interview Focus | Recognizing that even though walking directly between any 2 arbitrarily distant intersections is technically allowed, doing so never costs less energy than covering that same distance through a sequence of individual unit steps between immediate numeric neighbors, meaning the entire problem reduces to a standard unweighted shortest path search over a graph where every intersection only connects to its immediate numeric neighbors and its own single special shortcut destination, all at a uniform cost of exactly 1 per connection. |

---

## Understand the Problem

Since walking directly between 2 intersections costs exactly their absolute numeric difference in energy, and this cost is always exactly equal to the sum of taking that same total distance through a sequence of individual single step moves between immediate numeric neighbors, there is never any actual energy savings gained from a single large walking jump compared to breaking it down into unit steps. This means the only genuinely useful connections in the entire city are moving to an immediately adjacent intersection at unit cost, or taking a single intersection's own special 1 way shortcut, also at unit cost, reducing the whole problem to a standard shortest path search over a graph where every single connection costs exactly the same fixed amount.

> **A Simple Way to Picture This**
> 
> Picture every intersection connected only to its immediate left and right neighbors, plus 1 special one way express connection, all costing exactly the same single unit of energy to use. Since a longer direct walk never actually saves any energy compared to taking that same distance in individual steps, only these simple unit cost connections ever matter for finding the truly cheapest route.

---

## Understand with Examples

### Example: 7 intersections where intersections 1 through 4 all shortcut directly to intersection 4

Starting from intersection 1, moving to intersection 2 costs 1 unit through regular adjacent walking. Taking intersection 1's own shortcut directly to intersection 4 also costs exactly 1 unit, reaching a much farther intersection for the same price as a single regular step. From intersection 4, moving to intersection 5 costs 1 more unit, then from intersection 5, its own shortcut to intersection 7 costs another single unit, matching the expected minimum energy values found in the given example.

![Following the cheapest combination of immediate neighbor steps and available shortcuts, all at uniform unit cost, directly gives the minimum energy needed to reach every intersection.](../images/cf-689b-mike-and-shortcuts/1786347024313-889818694.png)

*Following the cheapest combination of immediate neighbor steps and available shortcuts, all at uniform unit cost, directly gives the minimum energy needed to reach every intersection.*

### Example: 5 intersections where every intersection's shortcut simply points to itself

Since every shortcut here points directly back to its own starting intersection, none of them offer any actual benefit at all, meaning the only way to reach any other intersection is through regular step by step adjacent walking, correctly matching the expected values of 0, 1, 2, 3, and 4 for the 5 respective intersections.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: walking directly between 2 intersections a fixed numeric distance apart always costs exactly the same total energy as covering that same distance through individual unit steps between immediate neighbors.  
>   
> Observation 2: this guarantees that no single large walking jump can ever be more efficient than an equivalent sequence of unit steps, making large direct jumps completely unnecessary to ever consider explicitly.  
>   
> Observation 3: the only connections that ever matter for finding the truly minimum energy path are moving to an immediately adjacent intersection, and using an intersection's own single special shortcut, both costing exactly 1 unit of energy each.  
>   
> Observation 4: since every meaningful connection in this simplified graph costs the exact same uniform amount, a standard unweighted breadth first search directly computes the minimum energy needed to reach every intersection.  
>   
> Observation 5: performing this search once from intersection 1 correctly and efficiently answers the entire problem for every single intersection simultaneously.

![Since every meaningful connection costs exactly the same uniform amount, a standard unweighted breadth first search directly computes the minimum energy needed to reach every intersection.](../images/cf-689b-mike-and-shortcuts/1786347025929-145787676.png)

*Since every meaningful connection costs exactly the same uniform amount, a standard unweighted breadth first search directly computes the minimum energy needed to reach every intersection.*

This turns the problem into a standard unweighted shortest path search, connecting every intersection only to its immediate numeric neighbors and its own single special shortcut, all at uniform unit cost.

---

## Brute Force Solution

A more roundabout way to solve this is to treat the problem as a general weighted shortest path problem, building a complete graph including every possible direct walking connection between every pair of intersections, and running a general purpose weighted shortest path algorithm such as Dijkstra's algorithm.

### Step by step algorithm

- Build a complete graph including a direct walking edge between every possible pair of intersections, weighted by their absolute numeric difference.
- Also include every intersection's own special 1 way shortcut edge, weighted at a fixed cost of 1.
- Run a general purpose weighted shortest path algorithm, such as Dijkstra's algorithm, starting from intersection 1.
- Report the computed minimum distance to every intersection as the final answer.

![Building a complete graph with every possible direct walking connection and running a general weighted shortest path algorithm works correctly but requires storing and processing a number of edges that grows with the square of the intersection count, becoming completely impractical for larger cities.](../images/cf-689b-mike-and-shortcuts/1786347027559-671094913.png)

*Building a complete graph with every possible direct walking connection and running a general weighted shortest path algorithm works correctly but requires storing and processing a number of edges that grows with the square of the intersection count, becoming completely impractical for larger cities.*

**python**

```python
import heapq

def brute_force(n, a):
    INF = float('inf')
    dist = [INF] * (n + 1)
    dist[1] = 0
    heap = [(0, 1)]
    while heap:
        d, u = heapq.heappop(heap)
        if d > dist[u]:
            continue
        for v in range(1, n + 1):
            if v == u:
                continue
            w = abs(u - v)
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
                heapq.heappush(heap, (dist[v], v))
        if dist[u] + 1 < dist[a[u - 1]]:
            dist[a[u - 1]] = dist[u] + 1
            heapq.heappush(heap, (dist[a[u - 1]], a[u - 1]))
    return dist[1:]
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Build a complete graph with every possible direct walking
    // edge, then run a general weighted shortest path algorithm.
    // Omitted here for brevity, mirrors the approach above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a) {
    // Build a complete graph with every possible direct walking
    // edge, then run a general weighted shortest path algorithm.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every possible pair of intersections is treated as directly connected by a walking edge, weighted by their absolute numeric difference.
- Every intersection's own special shortcut is also included as a fixed cost 1 way edge.
- A general purpose weighted shortest path algorithm processes this complete graph to compute the minimum distance to every intersection.

---

## Analyze the Brute Force

This method is correct, but building a complete graph with a direct walking edge between every possible pair of intersections requires storing and processing a number of edges that scales with the square of the intersection count, which becomes completely impractical given this problem's limit of up to 2e5 intersections.

> **Time and Space Complexity**
> 
> Time: O(intersection count squared times the logarithm of the intersection count), from processing the complete graph with a general weighted shortest path algorithm.  
> Space: O(intersection count squared) for storing every possible direct walking edge.

Since a single large direct walking jump never actually costs less energy than covering that same distance through individual unit steps, there is no need to ever consider large direct jumps as genuine graph connections at all.

---

## Optimize the Solution

Model the city as a simplified graph where every intersection connects only to its immediate numeric neighbors and its own single special shortcut, all at a uniform cost of 1, then run a standard unweighted breadth first search starting from intersection 1.

- For every intersection, identify its immediate left neighbor, immediate right neighbor, and its own special shortcut destination as the only relevant connections.
- Initialize intersection 1's distance as 0 and every other intersection's distance as unknown.
- Perform a standard breadth first search starting from intersection 1, exploring these simplified connections level by level.
- Report the discovered distance to every intersection as the final minimum energy required to reach it.

---

## Optimized Solution

### Dry run for 7 intersections where intersections 1 through 4 all shortcut to intersection 4

Starting the breadth first search from intersection 1 with a distance of 0, its immediate neighbor intersection 2 and its shortcut destination intersection 4 both become reachable at a distance of 1. From intersection 4, its immediate neighbors intersection 3 and intersection 5 become reachable at a distance of 2. Continuing this process, intersection 6 and intersection 7 eventually become reachable at a distance of 3, exactly matching the expected minimum energy values.

### Why This Works

Since walking directly between 2 intersections always costs exactly the same total energy as covering that same distance through individual unit steps between immediate neighbors, no large direct jump can ever be strictly more efficient than the equivalent sequence of unit steps, making it completely safe to only ever consider immediate neighbor connections and the 1 special shortcut per intersection. Because every 1 of these simplified connections costs exactly the same uniform amount, a standard unweighted breadth first search correctly and efficiently computes the true minimum energy needed to reach every intersection.

![Since large direct jumps never save energy compared to unit steps, a standard unweighted breadth first search over the simplified neighbor and shortcut connections correctly computes every minimum distance.](../images/cf-689b-mike-and-shortcuts/1786347029103-643726864.png)

*Since large direct jumps never save energy compared to unit steps, a standard unweighted breadth first search over the simplified neighbor and shortcut connections correctly computes every minimum distance.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, a):
    INF = float('inf')
    dist = [INF] * (n + 1)
    dist[1] = 0
    queue = deque([1])

    while queue:
        u = queue.popleft()
        neighbors = []
        if u > 1:
            neighbors.append(u - 1)
        if u < n:
            neighbors.append(u + 1)
        neighbors.append(a[u - 1])

        for v in neighbors:
            if dist[v] == INF:
                dist[v] = dist[u] + 1
                queue.append(v)

    return dist[1:]
```

**java**

```java
static int[] solve(int n, int[] a) {
    int[] dist = new int[n + 1];
    Arrays.fill(dist, -1);
    dist[1] = 0;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);

    while (!queue.isEmpty()) {
        int u = queue.poll();
        int[] neighbors = {u > 1 ? u - 1 : 0, u < n ? u + 1 : 0, a[u - 1]};
        for (int v : neighbors) {
            if (v != 0 && dist[v] == -1) {
                dist[v] = dist[u] + 1;
                queue.add(v);
            }
        }
    }

    int[] result = new int[n];
    for (int i = 1; i <= n; i++) result[i - 1] = dist[i];
    return result;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a) {
    vector<int> dist(n + 1, -1);
    dist[1] = 0;
    queue<int> q;
    q.push(1);

    while (!q.empty()) {
        int u = q.front(); q.pop();
        vector<int> neighbors;
        if (u > 1) neighbors.push_back(u - 1);
        if (u < n) neighbors.push_back(u + 1);
        neighbors.push_back(a[u - 1]);

        for (int v : neighbors) {
            if (dist[v] == -1) {
                dist[v] = dist[u] + 1;
                q.push(v);
            }
        }
    }

    return vector<int>(dist.begin() + 1, dist.end());
}
```

---

## Further Optimization (If Possible)

Since every intersection is processed exactly once during the breadth first search, and each 1 only ever examines a small constant number of simplified connections, this approach already runs in time directly proportional to the number of intersections, matching the theoretical lower bound since every intersection must be examined at least once to determine its own minimum distance.

> **Why There Is Only One Real Rule Here**
> 
> Once it is recognized that only immediate neighbor connections and each intersection's own single shortcut ever matter, a standard unweighted breadth first search is already the simplest and fastest possible way to compute every minimum distance.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (complete graph with general weighted shortest path) | O(intersection count squared times log(intersection count)) | O(intersection count squared) | Correct but completely impractical given the problem's constraints. |
| Optimized (simplified graph with unweighted BFS) | O(intersection count) | O(intersection count) | The expected answer, exploiting the guaranteed equivalence between large jumps and equivalent unit steps. |

---

## Key Takeaways

The core idea is that since a large direct walking jump never actually saves energy compared to an equivalent sequence of unit steps, only immediate neighbor connections and each intersection's own single special shortcut ever matter, letting a standard unweighted breadth first search directly and efficiently compute every minimum distance.

### Common Mistakes

- Attempting to build a complete graph including every possible direct walking connection, leading to a running time and memory usage far too large given the problem's constraints.
- Using a general weighted shortest path algorithm when the problem actually reduces to a much simpler unweighted breadth first search.
- Forgetting that shortcuts only work in a single fixed direction, incorrectly allowing traversal backward along a shortcut.
- Forgetting to also include the immediate left neighbor connection in addition to the immediate right neighbor and the shortcut destination.

### Edge Cases

| Case | Detail |
|---|---|
| An intersection whose own shortcut points directly back to itself | Correctly contributes no benefit at all, since it does not actually connect to any different intersection. |
| The very first intersection, requiring 0 energy trivially | Correctly handled as the starting point of the search with an initial distance of 0. |
| Every shortcut chaining together to reach the very last intersection quickly | Correctly handled, since the breadth first search naturally finds the shortest combined path through any such chain. |
| No useful shortcuts anywhere in the entire city | Correctly falls back to standard step by step adjacent walking distances for every intersection. |

### Interview Tips

This problem rewards recognizing that a seemingly complex weighted shortest path problem, involving arbitrary direct walking costs, actually reduces to a much simpler unweighted breadth first search once the key equivalence between large jumps and equivalent unit steps is properly understood. Clearly explaining why no large direct jump can ever save energy compared to individual unit steps demonstrates a rigorous, proof backed simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if walking directly between 2 intersections could sometimes cost less than the sum of individual unit steps, think about how this key simplifying equivalence would break down entirely, requiring a full general weighted shortest path approach instead.  
>   
> If they say can you also reconstruct the actual optimal path to a given intersection, not just its distance, think about tracking a parent pointer alongside each computed distance during the breadth first search.  
>   
> If they say what if multiple shortcuts could start from the same intersection instead of just 1, think about how the simplified graph would need to include every 1 of those multiple shortcut connections instead of just a single 1 per intersection.

### Interview Follow up Questions

- Can you also reconstruct the actual shortest path to a given intersection, not just its minimum energy cost?
- What would happen if walking directly between 2 intersections could sometimes cost less than the sum of individual unit steps?
- How would this approach need to change if multiple shortcuts could start from the same intersection instead of just 1?
- Why does a large direct walking jump never actually save energy compared to an equivalent sequence of unit steps?

### Pattern Connections

- Implicit graph simplification, a broadly reusable technique whenever a seemingly complete or dense graph structure can be reduced to a much sparser equivalent without losing correctness.
- Unweighted breadth first search shortest paths, a foundational technique whenever every meaningful graph connection shares the exact same uniform cost.
- Directed shortcut edges combined with undirected local movement, a recurring theme across many grid or line based shortest path problems.

> **Complexity Summary**
> 
> The optimized method runs in O(intersection count) time using a single unweighted breadth first search, with O(intersection count) additional space for the distance tracking.

---

## Final Summary

- Pattern: unweighted breadth first search shortest paths over a simplified implicit graph.
- Core Idea: since large direct walking jumps never save energy over equivalent unit steps, only immediate neighbors and each intersection's own shortcut ever matter as connections.
- Time: O(intersection count) for the optimized unweighted BFS approach, compared to a far slower general weighted shortest path algorithm over a complete graph.
- Space: O(intersection count) for the distance tracking array, compared to O(intersection count squared) for storing every possible direct walking edge.
- Most Important Observation: walking cost between 2 intersections always exactly equals the sum of covering that same distance through individual unit steps, eliminating any benefit from large direct jumps.
- Interview Difficulty: intermediate, requiring recognition of the key equivalence that simplifies a seemingly weighted problem into a much simpler unweighted one.
- One line memory trick: connect every intersection only to its immediate neighbors and its own shortcut, then run a standard unweighted BFS from intersection 1.

---

# Practice in the code editor

## Problem

Recently, Mike was very busy with studying for exams and contests. Now he is going to chill a bit by doing some sightseeing in the city.

The city consists of n intersections numbered from 1 to n. Mike starts walking from his house located at intersection number 1 and goes along some sequence of intersections. Walking from intersection i to intersection j requires |i - j| units of energy. The total energy spent by Mike to visit a sequence of intersections p_1 = 1, p_2, ..., p_k is equal to the sum of |p_i - p_(i+1)| over all consecutive pairs.

Of course, walking would be boring if there were no shortcuts. A shortcut is a special path that allows Mike to walk from one intersection to another using only 1 unit of energy. There are exactly n shortcuts in Mike's city: the i-th of them allows walking from intersection i to intersection a_i (with i <= a_i), but not in the opposite direction. So there is exactly one shortcut starting at each intersection. Formally, for each step from p_i to p_(i+1) with p_(i+1) = a_(p_i) and a_(p_i) != p_i, Mike spends only 1 unit of energy instead of |p_i - p_(i+1)|.

Before going on his adventure, Mike asks you to find the minimum amount of energy required to reach each of the intersections from his home. Formally, for each 1 <= i <= n, find the minimum possible total energy of a sequence p_1 = 1, p_2, ..., p_k = i.

Input format:
The first line contains a single integer n. The second line contains n integers a_1, a_2, ..., a_n separated by spaces, where a_i is the end of the shortcut that starts at intersection i.

Output format:
Print n integers m_1, m_2, ..., m_n on one line separated by spaces, where m_i is the minimum energy needed to reach intersection i from intersection 1.

## Examples

**Example 1**

```
Input:  n = 3, a = [2,2,3]
Output: [0,1,2]
```

Intersection 1 needs 0 energy. Intersection 2 is reached by the shortcut 1 -> 2 for 1 unit. Intersection 3 is reached by 1 -> 2 (shortcut, 1 unit) and then 2 -> 3 on foot (1 unit), for a total of 2.
**Example 2**

```
Input:  n = 7, a = [4,4,4,4,7,7,7]
Output: [0,1,2,1,2,3,3]
```

The shortcut 1 -> 4 costs 1, so m_4 = 1. Walking gives m_2 = 1 and m_3 = 2. From 4, walking to 5 gives m_5 = 2. From 5 the shortcut 5 -> 7 gives m_7 = 3, and walking 5 -> 6 gives m_6 = 3.

## Constraints

- `1 <= n <= 2 * 10^5`
- `i <= a_i <= n`

## Hints

<details><summary>Hint 1</summary>

A direct walk between two intersections always costs exactly the same as unit steps between them.

</details>

<details><summary>Hint 2</summary>

Only immediate neighbors and each intersection's own shortcut ever need to be considered as connections.

</details>

<details><summary>Hint 3</summary>

Run a standard unweighted BFS from intersection 1 over this simplified graph.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
2 2 3
```

Expected output:

```
0 1 2
```
**Test 2**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
0 1 2 3 4
```
**Test 3**

Input:

```
7
4 4 4 4 7 7 7
```

Expected output:

```
0 1 2 1 2 3 3
```

