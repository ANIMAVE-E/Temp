# Path with Maximum Probability

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, dijkstra, shortest path, heap, bellman ford · Category: Graphs

> Brute force to optimized: relaxing every edge in rounds as in Bellman-Ford versus Dijkstra with a max heap on the product of probabilities.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/path-with-maximum-probability  
Code editor: https://algorithmxlr8.io/solve-dsa/path-with-maximum-probability

## 1. Problem Statement

**Problem Summary:** In an undirected graph whose edges carry success probabilities, find the path from start to end whose product of probabilities is largest and return that product, or 0 if end cannot be reached.

| Aspect | Detail |
|---|---|
| Input | n nodes, an edge list, the success probability of each edge, start and end |
| Output | The largest product of probabilities over all paths from start to end, or 0 |
| Key Insight | Multiplying by a probability can never increase a value, so Dijkstra with a max heap works |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximum probability" path with probabilities on edges | Dijkstra on products instead of sums |
| Every weight is between 0 and 1 | Extending a path never improves it, which is exactly what Dijkstra needs |
| n up to 10^4 and 2 * 10^4 edges | O((n + m) log m) with a heap |

---

## 3. Understand the Problem

The success probability of a path is the product of the probabilities of its edges, and we want the most likely path. Every probability is at most 1, so adding an edge to a path can only keep its value or lower it. That mirrors shortest paths with non-negative weights, where adding an edge can only keep or raise the length. So Dijkstra works with the comparisons turned around: keep the best probability known for every node, always expand the node with the largest probability, and relax a neighbour with best[u] * p.

> **Analogy: Passing a Message Through Friends**
> 
> You want a message to reach a friend through a chain of people, and each handoff succeeds with some chance. A longer chain is never safer than the chain it extends. So you keep extending the most reliable chain you know, and the first time it reaches your friend, no other chain can do better.

---

## 4. Understand with Examples

### Example: n = 3, edges = [[0,1],[1,2],[0,2]], succProb = [0.5,0.5,0.2], start = 0, end = 2

The direct edge gives 0.2. The path 0 -> 1 -> 2 gives 0.5 * 0.5 = 0.25, which is larger, so the answer is 0.25000.

### Example: n = 3, edges = [[0,1]], succProb = [0.5], start = 0, end = 2

Node 2 has no edges at all, so no path exists and the answer is 0.00000.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The value of a path is a product, and every factor is between 0 and 1.  
>   
> Observation 2: So a path's value never increases when the path is extended, and a best path never needs to repeat a node.  
>   
> Observation 3: Taking -log of each probability would turn products into sums of non-negative weights, which shows that Dijkstra applies; working with the products directly avoids the logarithms.

So Dijkstra with a max heap solves it in O((n + m) log m).

---

## 6. Brute Force Solution

Use the Bellman-Ford idea. Start with prob[start] = 1 and 0 everywhere else. In each round, go over every edge in both directions and improve prob[b] with prob[a] * p whenever that is larger. A best path is simple, so it has at most n - 1 edges and n - 1 rounds are enough. Stop early when a round changes nothing.

**python**

```python
def max_probability(n, edges, succ_prob, start_node, end_node):
    prob = [0.0] * n
    prob[start_node] = 1.0
    for _ in range(n - 1):
        changed = False
        for (a, b), p in zip(edges, succ_prob):
            if prob[a] * p > prob[b]:
                prob[b] = prob[a] * p
                changed = True
            if prob[b] * p > prob[a]:
                prob[a] = prob[b] * p
                changed = True
        if not changed:
            break
    return prob[end_node]
```

**java**

```java
class Solution {
    public double maxProbability(int n, int[][] edges, double[] succProb, int start_node, int end_node) {
        double[] prob = new double[n];
        prob[start_node] = 1.0;
        for (int round = 0; round < n - 1; round++) {
            boolean changed = false;
            for (int i = 0; i < edges.length; i++) {
                int a = edges[i][0], b = edges[i][1];
                double p = succProb[i];
                if (prob[a] * p > prob[b]) {
                    prob[b] = prob[a] * p;
                    changed = true;
                }
                if (prob[b] * p > prob[a]) {
                    prob[a] = prob[b] * p;
                    changed = true;
                }
            }
            if (!changed) break;
        }
        return prob[end_node];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    double maxProbability(int n, vector<vector<int>>& edges, vector<double>& succProb, int start_node, int end_node) {
        vector<double> prob(n, 0.0);
        prob[start_node] = 1.0;
        for (int round = 0; round < n - 1; round++) {
            bool changed = false;
            for (int i = 0; i < (int)edges.size(); i++) {
                int a = edges[i][0], b = edges[i][1];
                double p = succProb[i];
                if (prob[a] * p > prob[b]) {
                    prob[b] = prob[a] * p;
                    changed = true;
                }
                if (prob[b] * p > prob[a]) {
                    prob[a] = prob[b] * p;
                    changed = true;
                }
            }
            if (!changed) break;
        }
        return prob[end_node];
    }
};
```

### Why the code is written this way

- After round k, every node whose best path uses at most k edges already holds its best value.
- A best path never repeats a node, because a loop multiplies by factors of at most 1, so n - 1 rounds cover every best path.
- Values only grow and never exceed the true best probability, so the final value is exact.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * m), up to n - 1 rounds over all m edges.  
> **Space:** O(n) for the probabilities.

**Limitation:** with n = 10^4 and m = 2 * 10^4 the worst case is about 2 * 10^8 relaxations. Each round revisits edges whose endpoints are already final.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Process nodes in order of their best probability, as Dijkstra does. Build an adjacency list, set best[start] = 1 and push (1, start) into a max heap (in Python, push the negated probability into heapq). Pop the node u with the largest probability. If the popped value is smaller than best[u], it is a stale entry, so skip it. If u is end, return its probability. Otherwise, for every neighbour v with edge probability p, if best[u] * p > best[v], update best[v] and push it. If the heap runs out without reaching end, return 0.

Dijkstra with a max heap on products gives O((n + m) log m).

---

## 9. Optimized Solution

### Dry run for n = 5, edges = [[0,1],[1,2],[2,4],[0,3],[3,4],[1,3]], succProb = [0.9,0.8,0.5,0.6,0.7,0.9], start = 0, end = 4

| Pop (prob, node) | Relaxations | best[0..4] | Heap after |
|---|---|---|---|
| (1.0, 0) | 1 gets 0.9, 3 gets 0.6 | 1, 0.9, 0, 0.6, 0 | (0.9, 1), (0.6, 3) |
| (0.9, 1) | 0 would get 0.81, no; 2 gets 0.72; 3 improves to 0.81 | 1, 0.9, 0.72, 0.81, 0 | (0.81, 3), (0.72, 2), (0.6, 3) |
| (0.81, 3) | 0 and 1 do not improve; 4 gets 0.81 * 0.7 = 0.567 | 1, 0.9, 0.72, 0.81, 0.567 | (0.72, 2), (0.6, 3), (0.567, 4) |
| (0.72, 2) | 1 would get 0.576, no; 4 would get 0.36, no | 1, 0.9, 0.72, 0.81, 0.567 | (0.6, 3), (0.567, 4) |
| (0.6, 3) | stale, 0.6 < best[3] = 0.81, skip | unchanged | (0.567, 4) |
| (0.567, 4) | end popped, return 0.567 | - | - |

**python**

```python
import heapq


def max_probability(n, edges, succ_prob, start_node, end_node):
    adj = [[] for _ in range(n)]
    for (a, b), p in zip(edges, succ_prob):
        adj[a].append((b, p))
        adj[b].append((a, p))
    best = [0.0] * n
    best[start_node] = 1.0
    heap = [(-1.0, start_node)]
    while heap:
        neg, u = heapq.heappop(heap)
        prob = -neg
        if prob < best[u]:
            continue
        if u == end_node:
            return prob
        for v, p in adj[u]:
            cand = prob * p
            if cand > best[v]:
                best[v] = cand
                heapq.heappush(heap, (-cand, v))
    return 0.0
```

**java**

```java
import java.util.*;

class Solution {
    public double maxProbability(int n, int[][] edges, double[] succProb, int start_node, int end_node) {
        List<List<double[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < edges.length; i++) {
            adj.get(edges[i][0]).add(new double[]{edges[i][1], succProb[i]});
            adj.get(edges[i][1]).add(new double[]{edges[i][0], succProb[i]});
        }
        double[] best = new double[n];
        best[start_node] = 1.0;
        PriorityQueue<double[]> pq = new PriorityQueue<>((x, y) -> Double.compare(y[0], x[0]));
        pq.offer(new double[]{1.0, start_node});
        while (!pq.isEmpty()) {
            double[] cur = pq.poll();
            double prob = cur[0];
            int u = (int) cur[1];
            if (prob < best[u]) continue;
            if (u == end_node) return prob;
            for (double[] e : adj.get(u)) {
                int v = (int) e[0];
                double cand = prob * e[1];
                if (cand > best[v]) {
                    best[v] = cand;
                    pq.offer(new double[]{cand, v});
                }
            }
        }
        return 0.0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    double maxProbability(int n, vector<vector<int>>& edges, vector<double>& succProb, int start_node, int end_node) {
        vector<vector<pair<int, double>>> adj(n);
        for (int i = 0; i < (int)edges.size(); i++) {
            adj[edges[i][0]].push_back({edges[i][1], succProb[i]});
            adj[edges[i][1]].push_back({edges[i][0], succProb[i]});
        }
        vector<double> best(n, 0.0);
        best[start_node] = 1.0;
        priority_queue<pair<double, int>> pq;
        pq.push({1.0, start_node});
        while (!pq.empty()) {
            auto [prob, u] = pq.top();
            pq.pop();
            if (prob < best[u]) continue;
            if (u == end_node) return prob;
            for (auto [v, p] : adj[u]) {
                double cand = prob * p;
                if (cand > best[v]) {
                    best[v] = cand;
                    pq.push({cand, v});
                }
            }
        }
        return 0.0;
    }
};
```

### Why This Works

When node u is popped with the largest probability in the heap, any other way of reaching u must leave the heap through some node whose probability is at most that value, and then multiply by factors of at most 1. So nothing found later can beat best[u], and u is final. The first time end is popped, its probability is the maximum. If end is never popped, no path with a positive probability reaches it, and 0 is the correct answer.

> **Time and Space Complexity**
> 
> **Time:** O((n + m) log m), each successful relaxation pushes one heap entry.  
> **Space:** O(n + m) for the adjacency list, best and the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bellman-Ford relaxation rounds | O(n * m) | O(n) | Correct but slow in the worst case. |
| Dijkstra on -log(p) with sums | O((n + m) log m) | O(n + m) | Same idea, adds rounding from logarithms. |
| Dijkstra with a max heap on products | O((n + m) log m) | O(n + m) | Recommended. |

---

## 11. Key Takeaways

Dijkstra is not only for sums. It works whenever extending a path can never make it better, which holds for products of probabilities just as for sums of non-negative weights.

### Common Mistakes

- Using a min heap, which expands the least likely node first.
- Adding probabilities instead of multiplying them.
- Adding each edge in only one direction although the graph is undirected.
- Returning -1 or infinity when end is unreachable instead of 0.
- Starting best[start] at 0, so nothing can ever improve.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| end is unreachable | 0.00000. |
| An edge with probability 0 | It never helps; the neighbour keeps 0 unless another path reaches it. |
| Edges with probability 1 | Paths through them keep their value, so the answer can be 1.00000. |
| Direct edge worse than a longer path | The longer path wins, as in example 1. |
| No edges at all | 0.00000, since start != end. |

### Interview Tips

Explain why Dijkstra is valid before you use it: all probabilities are at most 1, so paths only lose value as they grow. Interviewers often ask exactly this question.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"some edges could have a factor greater than 1"**, think: then extending a path can improve it, Dijkstra breaks, and you need Bellman-Ford style relaxation together with a check for cycles that keep increasing the value.

### Interview Follow-up Questions

- How would you return the path itself, not only its probability?
- How would you answer many queries with different start nodes?
- What changes if the graph is directed?

### Pattern Connections

- Network Delay Time (Dijkstra with sums).
- Path With Minimum Effort (Dijkstra with max instead of a sum).
- Cheapest Flights Within K Stops (Bellman-Ford with a limit on the number of edges).

> **Complexity Summary**
> 
> Bellman-Ford relaxation takes O(n * m) time and O(n) space. Dijkstra with a max heap on products takes O((n + m) log m) time and O(n + m) space.

---

## 12. Final Summary

- **Pattern:** Dijkstra with a max heap on products.
- **Step 1:** build an undirected adjacency list, best[start] = 1.
- **Step 2:** pop the most likely node, relax neighbours with best[u] * p, return when end is popped, else 0.
- **Time:** O((n + m) log m); **Space:** O(n + m).

---

# Practice in the code editor

## Problem

You are given an undirected weighted graph of n nodes (0-indexed), represented by an edge list where edges[i] = [a, b] is an undirected edge connecting the nodes a and b with a probability of success of traversing that edge succProb[i].

Given two nodes start and end, find the path with the maximum probability of success to go from start to end and return its success probability.

If there is no path from start to end, return 0. Your answer will be accepted if it differs from the correct answer by at most 1e-5.

The success probability of a path is the product of the success probabilities of all the edges on it. On this website the answer is printed with exactly 5 digits after the decimal point, and the tests are chosen so that this rounding is never ambiguous.

Input format: the first line has n and m, where m is the number of edges. Each of the next m lines has three values a, b and succProb[i]: the two nodes of the edge and its probability of success. The last line has start and end. When m is 0 there are no edge lines.

Output format: the maximum probability of success, printed with exactly 5 digits after the decimal point (for example 0.25000). Print 0.00000 when there is no path.

## Examples

**Example 1**

```
Input:  n = 3, edges = [[0,1],[1,2],[0,2]], succProb = [0.5,0.5,0.2], start = 0, end = 2
Output: 0.25000
```

There are two paths from start to end, one having a probability of success = 0.2 and the other has 0.5 * 0.5 = 0.25.
**Example 2**

```
Input:  n = 3, edges = [[0,1],[1,2],[0,2]], succProb = [0.5,0.5,0.3], start = 0, end = 2
Output: 0.30000
```

The direct edge from 0 to 2 has probability 0.3, which is better than the path 0 -> 1 -> 2 with probability 0.5 * 0.5 = 0.25.
**Example 3**

```
Input:  n = 3, edges = [[0,1]], succProb = [0.5], start = 0, end = 2
Output: 0.00000
```

There is no path between 0 and 2.

## Constraints

- `2 <= n <= 10^4`
- `0 <= start, end < n`
- `start != end`
- `0 <= a, b < n`
- `a != b`
- `0 <= succProb.length == edges.length <= 2*10^4`
- `0 <= succProb[i] <= 1`
- `There is at most one edge between every two nodes.`

## Hints

<details><summary>Hint 1</summary>

Multiplying by a probability can never make a path more likely. Which shortest path algorithm relies on paths never getting better as they grow?

</details>

<details><summary>Hint 2</summary>

Run Dijkstra, but store the largest probability known for each node and always expand the node with the largest probability, using a max heap.

</details>

<details><summary>Hint 3</summary>

Relax an edge with best[u] * p, skip stale heap entries, and return 0 if end is never reached.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 3
0 1 0.5
1 2 0.5
0 2 0.2
0 2
```

Expected output:

```
0.25000
```
**Test 2**

Input:

```
3 3
0 1 0.5
1 2 0.5
0 2 0.3
0 2
```

Expected output:

```
0.30000
```
**Test 3**

Input:

```
3 1
0 1 0.5
0 2
```

Expected output:

```
0.00000
```

