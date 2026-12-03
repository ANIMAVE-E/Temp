# Shortest Path Algorithms

*Graphs › Shortest Path*

Source: https://algorithmxlr8.io/dsa-topic/graphs-shortest-path

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-shortest-path-a15aa2e31aab20b5a2fa.mp4)

[![Video lesson](images/graphs-shortest-path/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-shortest-path-a15aa2e31aab20b5a2fa.mp4)

## Introduction

A **shortest path** is the cheapest way to go from one node of a graph to another. A **graph** is a set of **nodes** (also called vertices) joined by **edges**. Each edge can carry a number called its **weight**, such as a distance in km or a travel time.

Think of a maps app finding the quickest route from your home to the railway station. Each road is an edge and its travel time is the weight. The app must pick the route with the smallest total time.

Shortest path questions are some of the most common graph questions in interviews. The same ideas run real systems such as maps, network routers and flight search.

There is no single best algorithm. Four classic ones cover almost every case, and by the end you will know how each one works by hand and in code and which one to pick.

![Shortest path splits into BFS for no weights, Dijkstra for weights of 0 or more, Bellman-Ford for negative weights and Floyd-Warshall for every pair](images/graphs-shortest-path/01-overview-fd8434c0.png)

*Four algorithms and the graphs each one is built for.*

## 1. The Problem It Solves

Given a graph and a starting node called the **source**, find the smallest total weight needed to reach every other node. The total weight of a path is called its **cost** or **distance**.

### Fewest Edges Is Not Cheapest

Look at the small graph below. S joins T directly with weight 10. S also joins X with weight 2, and X joins T with weight 3.

![Graph with S joined to T by weight 10 and to X by weight 2, and X joined to T by weight 3](images/graphs-shortest-path/02-hops-vs-cost-bead2441.png)

*The direct edge costs 10 but the route through X costs only 5.*

The direct road uses only 1 edge but costs 10. The road through X uses 2 edges but costs 2 + 3 = 5. So the path with the fewest edges is not always the cheapest one.

### The Naive Way

The first idea is to list every path from the source to the target. Add up the weights of each path and keep the smallest.

A graph can have a huge number of paths. When every node joins every other node, the number of paths between two nodes grows like a factorial. Just 15 nodes already give billions of paths, so trying them all is far too slow.

We need a way that builds the answer from smaller answers instead of trying every path.

## 2. The Core Idea

Every algorithm in this doc keeps an array `dist`. `dist[v]` is the cheapest cost found so far from the source to node v.

At the start `dist[source] = 0` and every other entry is ∞ (infinity). ∞ simply means the node is not reached yet.

Then they all repeat one small step called **relaxation**. Take an edge from u to v with weight w. If `dist[u] + w` is smaller than `dist[v]`, then going through u is cheaper. We lower `dist[v]` to that new value.

![Node B with dist 4 joined to node E with dist 7 by an edge of weight 1, so E drops to 5](images/graphs-shortest-path/03-relax-ac6d4365.png)

*Relaxing the edge B to E lowers dist of E from 7 to 5.*

In the picture B has `dist` 4 and E has `dist` 7. The edge from B to E has weight 1. 4 + 1 = 5 is less than 7, so `dist[E]` becomes 5.

> 💡 **Relax the edge u → v with weight w: if `dist[u] + w` is less than `dist[v]`, set `dist[v] = dist[u] + w`.** Every shortest path algorithm is this one step repeated in a clever order.

Why does this work? A shortest path to v must arrive from some neighbour u through one last edge. If we already know the true best cost to u, relaxing the edge u → v gives the true best cost to v.

The four algorithms differ only in the order in which they relax edges.

| Algorithm | Order of relaxing | Weights allowed | Answers for |
|---|---|---|---|
| BFS | Level by level with a queue | All the same | One source |
| Dijkstra | Closest unfinished node first | 0 or more | One source |
| Bellman-Ford | Every edge, V − 1 rounds | Negative too | One source |
| Floyd-Warshall | Every node as a middle stop | Negative too | Every pair |

## 3. BFS for Unweighted Graphs

When every edge has the same weight, the cheapest path is simply the one with the fewest edges. **BFS** (breadth first search) finds it by visiting nodes level by level.

BFS uses a **queue**. A queue is a line where the first node added is the first one taken out (FIFO). Nodes at distance 1 enter the queue before nodes at distance 2, so they are also finished first.

![Tree of 12 nodes with source 1 on top and the nodes grouped into levels 1 to 3](images/graphs-shortest-path/04-bfs-levels-c760752e.png)

*Starting from node 1, BFS reaches the nodes one level at a time.*

Here is the example graph with 12 nodes and source 1. Nodes 2, 3 and 4 touch node 1, so they are at distance 1. Their neighbours 5, 6, 7, 8 and 9 are at distance 2. Nodes 10, 11 and 12 are at distance 3.

### Queue Dry Run

| Step | Pop | New nodes added | Queue after |
|---|---|---|---|
| 1 | 1 | 2, 3, 4 (dist 1) | [2, 3, 4] |
| 2 | 2 | 5, 6 (dist 2) | [3, 4, 5, 6] |
| 3 | 3 | 7 (dist 2) | [4, 5, 6, 7] |
| 4 | 4 | 8, 9 (dist 2) | [5, 6, 7, 8, 9] |
| 5 | 5 | 10, 11 (dist 3) | [6, 7, 8, 9, 10, 11] |
| 6 | 6 | none | [7, 8, 9, 10, 11] |
| 7 | 7 | 12 (dist 3) | [8, 9, 10, 11, 12] |
| 8 to 12 | 8, 9, 10, 11, 12 | none | [ ] |

The first time BFS reaches a node it is always through the fewest edges. So `dist[nb] = dist[node] + 1` is final at once and every node enters the queue only once.

The path from 1 to 12 is 1 → 3 → 7 → 12 with distance 3.

> **Note:** BFS gives wrong answers when the weights differ. In the S and X example above it would pick the direct edge with cost 10 instead of the path with cost 5.

## 4. Dijkstra's Algorithm

**Dijkstra's algorithm** finds the cheapest cost from one source to every node when no weight is negative. It is BFS with one change. Instead of the oldest node in a queue, it always takes the node with the smallest `dist` so far.

To find that node fast it uses a **min-heap**, also called a priority queue. A min-heap hands back its smallest item in O(log n) time.

### The Greedy Rule

- Set `dist[source] = 0` and every other entry to ∞. Push the pair (0, source) into the heap.
- Pop the pair with the smallest distance. If that node is already **settled** (finished), skip it.
- Mark the node settled. Its `dist` is now final.
- Relax every edge going out of it. Each time a `dist` value drops, push the new pair into the heap.
- Repeat until the heap is empty.

Why is the popped node final? All weights are 0 or more. Any other route to it must leave through a node whose `dist` is at least as big, and more edges can only add cost. So no later route can beat it.

> 💡 **The smallest unsettled distance is already final** as long as no weight is negative. That is why Dijkstra can settle one node at a time and never come back.

### Dry Run From A

We use a graph with 8 nodes A to H and 11 roads that go both ways. The source is A and we want the cheapest cost to H. Each box shows the node and its current `dist`.

![Weighted graph of nodes A to H with A at 0 and all other nodes at infinity](images/graphs-shortest-path/05-dijkstra-graph-eaa4d74d.png)

*At the start only A is known, with distance 0.*

Pop A with distance 0. Relax its edges. B becomes 0 + 4 = 4 and C becomes 0 + 2 = 2.

![A is popped and shown in red. B is now 4 and C is now 2 in blue.](images/graphs-shortest-path/06-dijkstra-pop-a-8e9c57fc.png)

*After popping A, B is 4 and C is 2.*

Pop C because 2 is the smallest. E becomes 2 + 5 = 7 and F becomes 2 + 6 = 8.

Pop B with 4. D becomes 4 + 3 = 7. E was 7 but the road through B gives 4 + 1 = 5, which is smaller. So E drops to 5 and the new pair (5, E) goes into the heap.

![A and C are settled in grey and B is popped in red. D is 7 and E is 5 in blue. F is 8 while G and H are still infinity.](images/graphs-shortest-path/07-dijkstra-pop-b-8bb83b09.png)

*Popping B lowers E from 7 to 5.*

Pop E with 5. G becomes 5 + 3 = 8 and H becomes 5 + 4 = 9.

Pop D with 7. The road to G gives 7 + 2 = 9, which is not better than 8. The old pair (7, E) comes out next. E is already settled, so we skip it.

Pop F and G with 8. F offers H the cost 8 + 2 = 10 and G offers 8 + 1 = 9. Neither beats 9. Last we pop H with 9 and the heap is empty.

| Pop | Node, dist | Relaxed edges | dist of A B C D E F G H |
|---|---|---|---|
| 1 | A, 0 | B = 0 + 4 = 4, C = 0 + 2 = 2 | 0 4 2 ∞ ∞ ∞ ∞ ∞ |
| 2 | C, 2 | E = 2 + 5 = 7, F = 2 + 6 = 8 | 0 4 2 ∞ 7 8 ∞ ∞ |
| 3 | B, 4 | D = 4 + 3 = 7, E = 4 + 1 = 5 | 0 4 2 7 5 8 ∞ ∞ |
| 4 | E, 5 | G = 5 + 3 = 8, H = 5 + 4 = 9 | 0 4 2 7 5 8 8 9 |
| 5 | D, 7 | G: 7 + 2 = 9, no better | 0 4 2 7 5 8 8 9 |
| 6 | old (7, E) | skipped, E is settled | 0 4 2 7 5 8 8 9 |
| 7 | F, 8 | H: 8 + 2 = 10, no better | 0 4 2 7 5 8 8 9 |
| 8 | G, 8 | H: 8 + 1 = 9, no better | 0 4 2 7 5 8 8 9 |
| 9 | H, 9 | nothing new | 0 4 2 7 5 8 8 9 |

![Final distances on every node. The route A to B to E to H is shown in red and H is 9.](images/graphs-shortest-path/08-dijkstra-final-4d8044cc.png)

*The red nodes A, B, E and H form the cheapest route to H.*

The cheapest route to H is A → B → E → H with cost 4 + 1 + 4 = **9**. The route A → B → E → G → H also costs 9, so both are correct.

To print the route itself, keep a `parent` array. Whenever `dist[v]` drops, set `parent[v] = u`. At the end walk back from H to A through `parent`.

### Negative Weights Break It

Now take a small graph with one negative edge. A → B costs 2 and A → C costs 3. C → B costs −2 and B → D costs 1.

![Small graph with the edge C to B costing minus 2. Dijkstra leaves D at 3 instead of 2.](images/graphs-shortest-path/09-negative-edge-80582cef.png)

*Dijkstra settles B too early and leaves D at 3 instead of 2.*

Dijkstra pops B first with 2 and settles it. B then gives D the cost 3. Later C is popped and finds B for 3 − 2 = 1. But B is already settled, so its edge to D is never used again.

D stays at 3 while the real best path A → C → B → D costs 3 − 2 + 1 = 2. The greedy rule failed because a longer route became cheaper later.

> **Note:** Use Dijkstra only when every weight is 0 or more. For negative weights use Bellman-Ford.

## 5. Bellman-Ford Algorithm

**Bellman-Ford** finds the cheapest cost from one source to every node even when some weights are negative. It does not pick nodes in a clever order. It simply relaxes every edge, round after round.

A shortest path that does not repeat a node uses at most V − 1 edges, where V is the number of nodes. Each full round over all edges fixes at least one more edge of every shortest path. So after V − 1 rounds every `dist` is final.

### Why V − 1 Rounds

Take the path P → Q → R with weight 1 on each edge. Suppose the edge list holds Q → R before P → Q.

In round 1 the edge Q → R is checked first. Q is still ∞, so nothing happens. Then P → Q sets Q = 1. In round 2 the edge Q → R sets R = 2. Three nodes needed 2 rounds, which is V − 1.

> 💡 **Relax every edge V − 1 times.** If one more pass can still lower any `dist`, the graph has a negative cycle.

### Negative Cycles

A **negative cycle** is a loop whose weights add up to less than 0. For example X → Y costs 1, Y → Z costs −3 and Z → X costs 1. One trip round the loop costs −1.

Going round that loop again and again makes the cost smaller forever, so no shortest path exists. Bellman-Ford spots this with one extra pass after the V − 1 rounds. If any edge can still be relaxed, it reports a negative cycle.

### Dry Run From S

The graph below has 6 nodes and 10 one way edges. Two of them are negative. A → D costs −4 and B → C costs −3.

![Directed graph of six nodes from S to T. Edge A to D is minus 4 and edge B to C is minus 3.](images/graphs-shortest-path/10-bellman-graph-73246531.png)

*Only the source S starts at 0.*

We check the edges in this order, the same order as in the code. Here is round 1, one edge at a time.

| # | Edge, weight | Check | Result |
|---|---|---|---|
| 1 | S → A, 6 | 0 + 6 = 6 < ∞ | A = 6 |
| 2 | S → B, 7 | 0 + 7 = 7 < ∞ | B = 7 |
| 3 | A → C, 5 | 6 + 5 = 11 < ∞ | C = 11 |
| 4 | A → D, −4 | 6 − 4 = 2 < ∞ | D = 2 |
| 5 | B → A, 8 | 7 + 8 = 15, not < 6 | no change |
| 6 | B → D, 9 | 7 + 9 = 16, not < 2 | no change |
| 7 | B → C, −3 | 7 − 3 = 4 < 11 | C = 4 |
| 8 | C → T, 7 | 4 + 7 = 11 < ∞ | T = 11 |
| 9 | D → T, 15 | 2 + 15 = 17, not < 11 | no change |
| 10 | D → C, 7 | 2 + 7 = 9, not < 4 | no change |

Round 1 already found every final value because the edges came in a helpful order. Round 2 checks all 10 edges again and nothing changes, so the code stops early. The extra pass also changes nothing, so there is no negative cycle.

| Node | S | A | B | C | D | T |
|---|---|---|---|---|---|---|
| dist | 0 | 6 | 7 | 4 | 2 | 11 |

![Final distances on every node. The route S to B to C to T is shown in red and T is 11.](images/graphs-shortest-path/11-bellman-final-88e40334.png)

*The red route through B and C reaches T for 11.*

The cheapest route to T is S → B → C → T with cost 7 − 3 + 7 = **11**. Without the negative edge B → C the best route would cost 16.

> **Note:** In an undirected graph a negative edge can be walked back and forth. That alone is a negative cycle, so use Bellman-Ford with negative weights only on directed graphs.

## 6. Floyd-Warshall Algorithm

**Floyd-Warshall** finds the cheapest cost between **every pair** of nodes at once. It works with negative edges as long as there is no negative cycle.

It keeps a V × V table called a **distance matrix**. `dist[i][j]` is the best known cost from i to j. At the start it holds 0 on the diagonal and the edge weight where an edge exists. Every other cell is ∞.

### The Middle Stop Idea

Pick one node k and allow paths to pass through it. For every pair i and j, check if going i → k → j is cheaper than the best i → j so far. If it is, update `dist[i][j]`.

![A to B costs 3 and B to C costs 2, so the dotted route A to C drops from infinity to 5](images/graphs-shortest-path/13-floyd-via-b-981a7401.png)

*With B as the middle stop, A to C drops from ∞ to 5.*

With k = B the pair A to C had no route, so it was ∞. Going A → B → C costs 3 + 2 = 5, so `dist[A][C]` becomes 5.

We repeat this with every node as k, one after another. Once k has taken every value, a path may use any node as a middle stop. So every cell now holds the true shortest cost.

> 💡 **`dist[i][j] = min(dist[i][j], dist[i][k] + dist[k][j])`** for every i and j, with k as the outermost loop.

### Dry Run on 5 Nodes

The graph has 5 nodes A to E and 8 one way edges.

![Directed graph of five nodes A to E with eight weighted one way edges](images/graphs-shortest-path/12-floyd-graph-3f7dfaba.png)

*The 5 node graph for the all pairs dry run.*

This is the starting matrix. A row is the node we leave from and a column is the node we go to.

| From | A | B | C | D | E |
|---|---|---|---|---|---|
| A | 0 | 3 | ∞ | ∞ | 7 |
| B | ∞ | 0 | 2 | 6 | ∞ |
| C | ∞ | ∞ | 0 | 1 | ∞ |
| D | ∞ | ∞ | ∞ | 0 | 2 |
| E | ∞ | 4 | 8 | ∞ | 0 |

Now we try each node as k. The table lists every cell that changes.

| k | Pair | Old | Through k | New |
|---|---|---|---|---|
| A | none | - | - | - |
| B | A → C | ∞ | 3 + 2 = 5 | 5 |
| B | A → D | ∞ | 3 + 6 = 9 | 9 |
| B | E → C | 8 | 4 + 2 = 6 | 6 |
| B | E → D | ∞ | 4 + 6 = 10 | 10 |
| C | A → D | 9 | 5 + 1 = 6 | 6 |
| C | B → D | 6 | 2 + 1 = 3 | 3 |
| C | E → D | 10 | 6 + 1 = 7 | 7 |
| D | B → E | ∞ | 3 + 2 = 5 | 5 |
| D | C → E | ∞ | 1 + 2 = 3 | 3 |
| E | C → B | ∞ | 3 + 4 = 7 | 7 |
| E | D → B | ∞ | 2 + 4 = 6 | 6 |
| E | D → C | ∞ | 2 + 6 = 8 | 8 |

Notice that k = C used the value A → C = 5 that k = B had just found. That is why k must be the outer loop. Each round builds on the paths found in earlier rounds.

| From | A | B | C | D | E |
|---|---|---|---|---|---|
| A | 0 | 3 | 5 | 6 | 7 |
| B | ∞ | 0 | 2 | 3 | 5 |
| C | ∞ | 7 | 0 | 1 | 3 |
| D | ∞ | 6 | 8 | 0 | 2 |
| E | ∞ | 4 | 6 | 7 | 0 |

Column A stays ∞ except for A itself because no edge goes into A. The cheapest A to C is **5** through A → B → C. The cheapest A to E is 7 by the direct edge.

> **Note:** To check for a negative cycle after the loops, look at the diagonal. If any `dist[i][i]` is below 0, node i sits on a negative cycle.

## 7. Code Implementation

The program below holds all four algorithms and a `main` that runs every example from this doc. Each function takes the graph and returns the cheapest costs.

`bfs` returns the number of edges from `src` to each node, or −1 if a node is not reached. `dijkstra` and `bellmanFord` return the cheapest cost from `src` to each node.

`bellmanFord` returns an empty array when it finds a negative cycle. `floydWarshall` fills the matrix `dist` in place.

In `bfs` the nodes are numbered 1 to n as in the example. The others use 0 to n − 1, so A is 0 and H is 7. C# uses PascalCase names and Python uses snake_case.

Unreachable nodes keep the largest int value (∞ in Python). The Floyd-Warshall matrix uses `INF = 100000000` instead, so adding two of them cannot overflow.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <climits>
#include <string>
using namespace std;

vector<int> bfs(const vector<vector<int>>& adj, int src, int n) {
    vector<int> dist(n + 1, -1);
    queue<int> q;
    dist[src] = 0;
    q.push(src);
    while (!q.empty()) {
        int node = q.front();
        q.pop();
        for (int nb : adj[node]) {
            if (dist[nb] == -1) {
                dist[nb] = dist[node] + 1;
                q.push(nb);
            }
        }
    }
    return dist;
}

vector<int> dijkstra(const vector<vector<pair<int, int>>>& adj, int src, int n) {
    vector<int> dist(n, INT_MAX);
    vector<bool> settled(n, false);
    priority_queue<pair<int, int>, vector<pair<int, int>>, greater<pair<int, int>>> pq;
    dist[src] = 0;
    pq.push({0, src});
    while (!pq.empty()) {
        int u = pq.top().second;
        pq.pop();
        if (settled[u]) {
            continue;
        }
        settled[u] = true;
        for (auto [v, w] : adj[u]) {
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w;
                pq.push({dist[v], v});
            }
        }
    }
    return dist;
}

struct Edge {
    int u, v, w;
};

vector<int> bellmanFord(int n, int src, const vector<Edge>& edges) {
    vector<int> dist(n, INT_MAX);
    dist[src] = 0;
    for (int round = 1; round <= n - 1; round++) {
        bool updated = false;
        for (const Edge& e : edges) {
            if (dist[e.u] != INT_MAX && dist[e.u] + e.w < dist[e.v]) {
                dist[e.v] = dist[e.u] + e.w;
                updated = true;
            }
        }
        if (!updated) {
            break;
        }
    }
    for (const Edge& e : edges) {
        if (dist[e.u] != INT_MAX && dist[e.u] + e.w < dist[e.v]) {
            return {};
        }
    }
    return dist;
}

const int INF = 100000000;

void floydWarshall(int n, vector<vector<int>>& dist) {
    for (int k = 0; k < n; k++) {
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (dist[i][k] < INF && dist[k][j] < INF && dist[i][k] + dist[k][j] < dist[i][j]) {
                    dist[i][j] = dist[i][k] + dist[k][j];
                }
            }
        }
    }
}

int main() {
    int n = 12;
    vector<vector<int>> adj(n + 1);
    vector<pair<int, int>> roads = {{1, 2}, {1, 3}, {1, 4}, {2, 5}, {2, 6}, {3, 7}, {4, 8}, {4, 9}, {5, 10}, {5, 11}, {7, 12}};
    for (auto [u, v] : roads) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }
    vector<int> levels = bfs(adj, 1, n);
    cout << "BFS from 1:";
    for (int i = 1; i <= n; i++) {
        cout << " " << levels[i];
    }
    cout << "\n";

    string names = "ABCDEFGH";
    vector<vector<pair<int, int>>> graph(8);
    vector<Edge> weighted = {{0, 1, 4}, {0, 2, 2}, {1, 3, 3}, {1, 4, 1}, {2, 4, 5}, {2, 5, 6}, {3, 6, 2}, {4, 6, 3}, {4, 7, 4}, {5, 7, 2}, {6, 7, 1}};
    for (const Edge& e : weighted) {
        graph[e.u].push_back({e.v, e.w});
        graph[e.v].push_back({e.u, e.w});
    }
    vector<int> fromA = dijkstra(graph, 0, 8);
    cout << "Dijkstra from A:";
    for (int i = 0; i < 8; i++) {
        cout << " " << names[i] << "=" << fromA[i];
    }
    cout << "\n";

    string bfNames = "SABCDT";
    vector<Edge> edges = {{0, 1, 6}, {0, 2, 7}, {1, 3, 5}, {1, 4, -4}, {2, 1, 8}, {2, 4, 9}, {2, 3, -3}, {3, 5, 7}, {4, 5, 15}, {4, 3, 7}};
    vector<int> fromS = bellmanFord(6, 0, edges);
    cout << "Bellman-Ford from S:";
    for (int i = 0; i < 6; i++) {
        cout << " " << bfNames[i] << "=" << fromS[i];
    }
    cout << "\n";
    vector<Edge> loop = {{0, 1, 1}, {1, 2, -3}, {2, 0, 1}};
    cout << "Negative cycle X Y Z: " << (bellmanFord(3, 0, loop).empty() ? "found" : "none") << "\n";

    string fwNames = "ABCDE";
    vector<vector<int>> dist(5, vector<int>(5, INF));
    for (int i = 0; i < 5; i++) {
        dist[i][i] = 0;
    }
    vector<Edge> oneWay = {{0, 1, 3}, {0, 4, 7}, {1, 2, 2}, {1, 3, 6}, {2, 3, 1}, {3, 4, 2}, {4, 1, 4}, {4, 2, 8}};
    for (const Edge& e : oneWay) {
        dist[e.u][e.v] = e.w;
    }
    floydWarshall(5, dist);
    cout << "Floyd-Warshall:\n";
    for (int i = 0; i < 5; i++) {
        cout << fwNames[i] << ":";
        for (int j = 0; j < 5; j++) {
            cout << " " << (dist[i][j] == INF ? "INF" : to_string(dist[i][j]));
        }
        cout << "\n";
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] bfs(List<List<Integer>> adj, int src, int n) {
        int[] dist = new int[n + 1];
        Arrays.fill(dist, -1);
        Queue<Integer> q = new ArrayDeque<>();
        dist[src] = 0;
        q.offer(src);
        while (!q.isEmpty()) {
            int node = q.poll();
            for (int nb : adj.get(node)) {
                if (dist[nb] == -1) {
                    dist[nb] = dist[node] + 1;
                    q.offer(nb);
                }
            }
        }
        return dist;
    }

    static int[] dijkstra(List<List<int[]>> adj, int src, int n) {
        int[] dist = new int[n];
        boolean[] settled = new boolean[n];
        Arrays.fill(dist, Integer.MAX_VALUE);
        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> Integer.compare(a[0], b[0]));
        dist[src] = 0;
        pq.offer(new int[]{0, src});
        while (!pq.isEmpty()) {
            int u = pq.poll()[1];
            if (settled[u]) {
                continue;
            }
            settled[u] = true;
            for (int[] edge : adj.get(u)) {
                int v = edge[0], w = edge[1];
                if (dist[u] + w < dist[v]) {
                    dist[v] = dist[u] + w;
                    pq.offer(new int[]{dist[v], v});
                }
            }
        }
        return dist;
    }

    static class Edge {
        int u, v, w;

        Edge(int u, int v, int w) {
            this.u = u;
            this.v = v;
            this.w = w;
        }
    }

    static int[] bellmanFord(int n, int src, List<Edge> edges) {
        int[] dist = new int[n];
        Arrays.fill(dist, Integer.MAX_VALUE);
        dist[src] = 0;
        for (int round = 1; round <= n - 1; round++) {
            boolean updated = false;
            for (Edge e : edges) {
                if (dist[e.u] != Integer.MAX_VALUE && dist[e.u] + e.w < dist[e.v]) {
                    dist[e.v] = dist[e.u] + e.w;
                    updated = true;
                }
            }
            if (!updated) {
                break;
            }
        }
        for (Edge e : edges) {
            if (dist[e.u] != Integer.MAX_VALUE && dist[e.u] + e.w < dist[e.v]) {
                return new int[0];
            }
        }
        return dist;
    }

    static final int INF = 100000000;

    static void floydWarshall(int n, int[][] dist) {
        for (int k = 0; k < n; k++) {
            for (int i = 0; i < n; i++) {
                for (int j = 0; j < n; j++) {
                    if (dist[i][k] < INF && dist[k][j] < INF && dist[i][k] + dist[k][j] < dist[i][j]) {
                        dist[i][j] = dist[i][k] + dist[k][j];
                    }
                }
            }
        }
    }

    public static void main(String[] args) {
        int n = 12;
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) {
            adj.add(new ArrayList<>());
        }
        int[][] roads = {{1, 2}, {1, 3}, {1, 4}, {2, 5}, {2, 6}, {3, 7}, {4, 8}, {4, 9}, {5, 10}, {5, 11}, {7, 12}};
        for (int[] r : roads) {
            adj.get(r[0]).add(r[1]);
            adj.get(r[1]).add(r[0]);
        }
        int[] levels = bfs(adj, 1, n);
        StringBuilder sb = new StringBuilder("BFS from 1:");
        for (int i = 1; i <= n; i++) {
            sb.append(" ").append(levels[i]);
        }
        System.out.println(sb);

        String names = "ABCDEFGH";
        List<List<int[]>> graph = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            graph.add(new ArrayList<>());
        }
        int[][] weighted = {{0, 1, 4}, {0, 2, 2}, {1, 3, 3}, {1, 4, 1}, {2, 4, 5}, {2, 5, 6}, {3, 6, 2}, {4, 6, 3}, {4, 7, 4}, {5, 7, 2}, {6, 7, 1}};
        for (int[] e : weighted) {
            graph.get(e[0]).add(new int[]{e[1], e[2]});
            graph.get(e[1]).add(new int[]{e[0], e[2]});
        }
        int[] fromA = dijkstra(graph, 0, 8);
        sb = new StringBuilder("Dijkstra from A:");
        for (int i = 0; i < 8; i++) {
            sb.append(" ").append(names.charAt(i)).append("=").append(fromA[i]);
        }
        System.out.println(sb);

        String bfNames = "SABCDT";
        int[][] raw = {{0, 1, 6}, {0, 2, 7}, {1, 3, 5}, {1, 4, -4}, {2, 1, 8}, {2, 4, 9}, {2, 3, -3}, {3, 5, 7}, {4, 5, 15}, {4, 3, 7}};
        List<Edge> edges = new ArrayList<>();
        for (int[] e : raw) {
            edges.add(new Edge(e[0], e[1], e[2]));
        }
        int[] fromS = bellmanFord(6, 0, edges);
        sb = new StringBuilder("Bellman-Ford from S:");
        for (int i = 0; i < 6; i++) {
            sb.append(" ").append(bfNames.charAt(i)).append("=").append(fromS[i]);
        }
        System.out.println(sb);
        List<Edge> loop = List.of(new Edge(0, 1, 1), new Edge(1, 2, -3), new Edge(2, 0, 1));
        System.out.println("Negative cycle X Y Z: " + (bellmanFord(3, 0, loop).length == 0 ? "found" : "none"));

        String fwNames = "ABCDE";
        int[][] dist = new int[5][5];
        for (int i = 0; i < 5; i++) {
            Arrays.fill(dist[i], INF);
            dist[i][i] = 0;
        }
        int[][] oneWay = {{0, 1, 3}, {0, 4, 7}, {1, 2, 2}, {1, 3, 6}, {2, 3, 1}, {3, 4, 2}, {4, 1, 4}, {4, 2, 8}};
        for (int[] e : oneWay) {
            dist[e[0]][e[1]] = e[2];
        }
        floydWarshall(5, dist);
        System.out.println("Floyd-Warshall:");
        for (int i = 0; i < 5; i++) {
            sb = new StringBuilder(fwNames.charAt(i) + ":");
            for (int j = 0; j < 5; j++) {
                sb.append(" ").append(dist[i][j] == INF ? "INF" : String.valueOf(dist[i][j]));
            }
            System.out.println(sb);
        }
    }
}
```

**python**

```python
from collections import deque
import heapq


def bfs(adj, src, n):
    dist = [-1] * (n + 1)
    q = deque([src])
    dist[src] = 0
    while q:
        node = q.popleft()
        for nb in adj[node]:
            if dist[nb] == -1:
                dist[nb] = dist[node] + 1
                q.append(nb)
    return dist


def dijkstra(adj, src, n):
    dist = [float("inf")] * n
    settled = [False] * n
    dist[src] = 0
    pq = [(0, src)]
    while pq:
        _, u = heapq.heappop(pq)
        if settled[u]:
            continue
        settled[u] = True
        for v, w in adj[u]:
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
                heapq.heappush(pq, (dist[v], v))
    return dist


def bellman_ford(n, src, edges):
    dist = [float("inf")] * n
    dist[src] = 0
    for _ in range(n - 1):
        updated = False
        for u, v, w in edges:
            if dist[u] != float("inf") and dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
                updated = True
        if not updated:
            break
    for u, v, w in edges:
        if dist[u] != float("inf") and dist[u] + w < dist[v]:
            return []
    return dist


INF = 10**8


def floyd_warshall(n, dist):
    for k in range(n):
        for i in range(n):
            for j in range(n):
                if dist[i][k] < INF and dist[k][j] < INF and dist[i][k] + dist[k][j] < dist[i][j]:
                    dist[i][j] = dist[i][k] + dist[k][j]


if __name__ == "__main__":
    n = 12
    adj = [[] for _ in range(n + 1)]
    for u, v in [(1, 2), (1, 3), (1, 4), (2, 5), (2, 6), (3, 7), (4, 8), (4, 9), (5, 10), (5, 11), (7, 12)]:
        adj[u].append(v)
        adj[v].append(u)
    levels = bfs(adj, 1, n)
    print("BFS from 1: " + " ".join(str(levels[i]) for i in range(1, n + 1)))

    names = "ABCDEFGH"
    graph = [[] for _ in range(8)]
    for u, v, w in [(0, 1, 4), (0, 2, 2), (1, 3, 3), (1, 4, 1), (2, 4, 5), (2, 5, 6), (3, 6, 2), (4, 6, 3), (4, 7, 4), (5, 7, 2), (6, 7, 1)]:
        graph[u].append((v, w))
        graph[v].append((u, w))
    from_a = dijkstra(graph, 0, 8)
    print("Dijkstra from A: " + " ".join(f"{names[i]}={from_a[i]}" for i in range(8)))

    bf_names = "SABCDT"
    edges = [(0, 1, 6), (0, 2, 7), (1, 3, 5), (1, 4, -4), (2, 1, 8), (2, 4, 9), (2, 3, -3), (3, 5, 7), (4, 5, 15), (4, 3, 7)]
    from_s = bellman_ford(6, 0, edges)
    print("Bellman-Ford from S: " + " ".join(f"{bf_names[i]}={from_s[i]}" for i in range(6)))
    loop = [(0, 1, 1), (1, 2, -3), (2, 0, 1)]
    print("Negative cycle X Y Z: " + ("found" if not bellman_ford(3, 0, loop) else "none"))

    fw_names = "ABCDE"
    dist = [[INF] * 5 for _ in range(5)]
    for i in range(5):
        dist[i][i] = 0
    for u, v, w in [(0, 1, 3), (0, 4, 7), (1, 2, 2), (1, 3, 6), (2, 3, 1), (3, 4, 2), (4, 1, 4), (4, 2, 8)]:
        dist[u][v] = w
    floyd_warshall(5, dist)
    print("Floyd-Warshall:")
    for i in range(5):
        print(fw_names[i] + ": " + " ".join("INF" if x == INF else str(x) for x in dist[i]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    static int[] Bfs(List<List<int>> adj, int src, int n)
    {
        int[] dist = new int[n + 1];
        Array.Fill(dist, -1);
        Queue<int> q = new Queue<int>();
        dist[src] = 0;
        q.Enqueue(src);
        while (q.Count > 0)
        {
            int node = q.Dequeue();
            foreach (int nb in adj[node])
            {
                if (dist[nb] == -1)
                {
                    dist[nb] = dist[node] + 1;
                    q.Enqueue(nb);
                }
            }
        }
        return dist;
    }

    static int[] Dijkstra(List<List<(int v, int w)>> adj, int src, int n)
    {
        int[] dist = new int[n];
        bool[] settled = new bool[n];
        Array.Fill(dist, int.MaxValue);
        PriorityQueue<int, int> pq = new PriorityQueue<int, int>();
        dist[src] = 0;
        pq.Enqueue(src, 0);
        while (pq.Count > 0)
        {
            int u = pq.Dequeue();
            if (settled[u])
            {
                continue;
            }
            settled[u] = true;
            foreach (var (v, w) in adj[u])
            {
                if (dist[u] + w < dist[v])
                {
                    dist[v] = dist[u] + w;
                    pq.Enqueue(v, dist[v]);
                }
            }
        }
        return dist;
    }

    record Edge(int U, int V, int W);

    static int[] BellmanFord(int n, int src, List<Edge> edges)
    {
        int[] dist = new int[n];
        Array.Fill(dist, int.MaxValue);
        dist[src] = 0;
        for (int round = 1; round <= n - 1; round++)
        {
            bool updated = false;
            foreach (Edge e in edges)
            {
                if (dist[e.U] != int.MaxValue && dist[e.U] + e.W < dist[e.V])
                {
                    dist[e.V] = dist[e.U] + e.W;
                    updated = true;
                }
            }
            if (!updated)
            {
                break;
            }
        }
        foreach (Edge e in edges)
        {
            if (dist[e.U] != int.MaxValue && dist[e.U] + e.W < dist[e.V])
            {
                return new int[0];
            }
        }
        return dist;
    }

    const int INF = 100000000;

    static void FloydWarshall(int n, int[,] dist)
    {
        for (int k = 0; k < n; k++)
        {
            for (int i = 0; i < n; i++)
            {
                for (int j = 0; j < n; j++)
                {
                    if (dist[i, k] < INF && dist[k, j] < INF && dist[i, k] + dist[k, j] < dist[i, j])
                    {
                        dist[i, j] = dist[i, k] + dist[k, j];
                    }
                }
            }
        }
    }

    static void Main()
    {
        int n = 12;
        List<List<int>> adj = new List<List<int>>();
        for (int i = 0; i <= n; i++)
        {
            adj.Add(new List<int>());
        }
        int[,] roads = { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 2, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 }, { 4, 9 }, { 5, 10 }, { 5, 11 }, { 7, 12 } };
        for (int r = 0; r < roads.GetLength(0); r++)
        {
            adj[roads[r, 0]].Add(roads[r, 1]);
            adj[roads[r, 1]].Add(roads[r, 0]);
        }
        int[] levels = Bfs(adj, 1, n);
        StringBuilder sb = new StringBuilder("BFS from 1:");
        for (int i = 1; i <= n; i++)
        {
            sb.Append(' ').Append(levels[i]);
        }
        Console.WriteLine(sb);

        string names = "ABCDEFGH";
        List<List<(int v, int w)>> graph = new List<List<(int v, int w)>>();
        for (int i = 0; i < 8; i++)
        {
            graph.Add(new List<(int v, int w)>());
        }
        Edge[] weighted = { new Edge(0, 1, 4), new Edge(0, 2, 2), new Edge(1, 3, 3), new Edge(1, 4, 1), new Edge(2, 4, 5), new Edge(2, 5, 6), new Edge(3, 6, 2), new Edge(4, 6, 3), new Edge(4, 7, 4), new Edge(5, 7, 2), new Edge(6, 7, 1) };
        foreach (Edge e in weighted)
        {
            graph[e.U].Add((e.V, e.W));
            graph[e.V].Add((e.U, e.W));
        }
        int[] fromA = Dijkstra(graph, 0, 8);
        sb = new StringBuilder("Dijkstra from A:");
        for (int i = 0; i < 8; i++)
        {
            sb.Append(' ').Append(names[i]).Append('=').Append(fromA[i]);
        }
        Console.WriteLine(sb);

        string bfNames = "SABCDT";
        List<Edge> edges = new List<Edge> { new Edge(0, 1, 6), new Edge(0, 2, 7), new Edge(1, 3, 5), new Edge(1, 4, -4), new Edge(2, 1, 8), new Edge(2, 4, 9), new Edge(2, 3, -3), new Edge(3, 5, 7), new Edge(4, 5, 15), new Edge(4, 3, 7) };
        int[] fromS = BellmanFord(6, 0, edges);
        sb = new StringBuilder("Bellman-Ford from S:");
        for (int i = 0; i < 6; i++)
        {
            sb.Append(' ').Append(bfNames[i]).Append('=').Append(fromS[i]);
        }
        Console.WriteLine(sb);
        List<Edge> loop = new List<Edge> { new Edge(0, 1, 1), new Edge(1, 2, -3), new Edge(2, 0, 1) };
        Console.WriteLine("Negative cycle X Y Z: " + (BellmanFord(3, 0, loop).Length == 0 ? "found" : "none"));

        string fwNames = "ABCDE";
        int[,] dist = new int[5, 5];
        for (int i = 0; i < 5; i++)
        {
            for (int j = 0; j < 5; j++)
            {
                dist[i, j] = i == j ? 0 : INF;
            }
        }
        Edge[] oneWay = { new Edge(0, 1, 3), new Edge(0, 4, 7), new Edge(1, 2, 2), new Edge(1, 3, 6), new Edge(2, 3, 1), new Edge(3, 4, 2), new Edge(4, 1, 4), new Edge(4, 2, 8) };
        foreach (Edge e in oneWay)
        {
            dist[e.U, e.V] = e.W;
        }
        FloydWarshall(5, dist);
        Console.WriteLine("Floyd-Warshall:");
        for (int i = 0; i < 5; i++)
        {
            sb = new StringBuilder(fwNames[i] + ":");
            for (int j = 0; j < 5; j++)
            {
                sb.Append(' ').Append(dist[i, j] == INF ? "INF" : dist[i, j].ToString());
            }
            Console.WriteLine(sb);
        }
    }
}
```

**go**

```go
package main

import (
	"container/heap"
	"fmt"
	"math"
)

func bfs(adj [][]int, src int, n int) []int {
	dist := make([]int, n+1)
	for i := range dist {
		dist[i] = -1
	}
	q := []int{src}
	dist[src] = 0
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		for _, nb := range adj[node] {
			if dist[nb] == -1 {
				dist[nb] = dist[node] + 1
				q = append(q, nb)
			}
		}
	}
	return dist
}

type Item struct {
	dist, node int
}

type MinHeap []Item

func (h MinHeap) Len() int           { return len(h) }
func (h MinHeap) Less(i, j int) bool { return h[i].dist < h[j].dist }
func (h MinHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *MinHeap) Push(x interface{})        { *h = append(*h, x.(Item)) }
func (h *MinHeap) Pop() interface{} {
	old := *h
	it := old[len(old)-1]
	*h = old[:len(old)-1]
	return it
}

func dijkstra(adj [][][2]int, src int, n int) []int {
	dist := make([]int, n)
	for i := range dist {
		dist[i] = math.MaxInt64
	}
	settled := make([]bool, n)
	dist[src] = 0
	pq := &MinHeap{{0, src}}
	for pq.Len() > 0 {
		u := heap.Pop(pq).(Item).node
		if settled[u] {
			continue
		}
		settled[u] = true
		for _, e := range adj[u] {
			v, w := e[0], e[1]
			if dist[u]+w < dist[v] {
				dist[v] = dist[u] + w
				heap.Push(pq, Item{dist[v], v})
			}
		}
	}
	return dist
}

type Edge struct {
	u, v, w int
}

func bellmanFord(n int, src int, edges []Edge) []int {
	dist := make([]int, n)
	for i := range dist {
		dist[i] = math.MaxInt64
	}
	dist[src] = 0
	for round := 1; round <= n-1; round++ {
		updated := false
		for _, e := range edges {
			if dist[e.u] != math.MaxInt64 && dist[e.u]+e.w < dist[e.v] {
				dist[e.v] = dist[e.u] + e.w
				updated = true
			}
		}
		if !updated {
			break
		}
	}
	for _, e := range edges {
		if dist[e.u] != math.MaxInt64 && dist[e.u]+e.w < dist[e.v] {
			return nil
		}
	}
	return dist
}

const INF = 100000000

func floydWarshall(n int, dist [][]int) {
	for k := 0; k < n; k++ {
		for i := 0; i < n; i++ {
			for j := 0; j < n; j++ {
				if dist[i][k] < INF && dist[k][j] < INF && dist[i][k]+dist[k][j] < dist[i][j] {
					dist[i][j] = dist[i][k] + dist[k][j]
				}
			}
		}
	}
}

func main() {
	n := 12
	adj := make([][]int, n+1)
	roads := [][2]int{{1, 2}, {1, 3}, {1, 4}, {2, 5}, {2, 6}, {3, 7}, {4, 8}, {4, 9}, {5, 10}, {5, 11}, {7, 12}}
	for _, r := range roads {
		adj[r[0]] = append(adj[r[0]], r[1])
		adj[r[1]] = append(adj[r[1]], r[0])
	}
	levels := bfs(adj, 1, n)
	fmt.Print("BFS from 1:")
	for i := 1; i <= n; i++ {
		fmt.Print(" ", levels[i])
	}
	fmt.Println()

	names := "ABCDEFGH"
	graph := make([][][2]int, 8)
	weighted := []Edge{{0, 1, 4}, {0, 2, 2}, {1, 3, 3}, {1, 4, 1}, {2, 4, 5}, {2, 5, 6}, {3, 6, 2}, {4, 6, 3}, {4, 7, 4}, {5, 7, 2}, {6, 7, 1}}
	for _, e := range weighted {
		graph[e.u] = append(graph[e.u], [2]int{e.v, e.w})
		graph[e.v] = append(graph[e.v], [2]int{e.u, e.w})
	}
	fromA := dijkstra(graph, 0, 8)
	fmt.Print("Dijkstra from A:")
	for i := 0; i < 8; i++ {
		fmt.Printf(" %c=%d", names[i], fromA[i])
	}
	fmt.Println()

	bfNames := "SABCDT"
	edges := []Edge{{0, 1, 6}, {0, 2, 7}, {1, 3, 5}, {1, 4, -4}, {2, 1, 8}, {2, 4, 9}, {2, 3, -3}, {3, 5, 7}, {4, 5, 15}, {4, 3, 7}}
	fromS := bellmanFord(6, 0, edges)
	fmt.Print("Bellman-Ford from S:")
	for i := 0; i < 6; i++ {
		fmt.Printf(" %c=%d", bfNames[i], fromS[i])
	}
	fmt.Println()
	loop := []Edge{{0, 1, 1}, {1, 2, -3}, {2, 0, 1}}
	result := "none"
	if bellmanFord(3, 0, loop) == nil {
		result = "found"
	}
	fmt.Println("Negative cycle X Y Z: " + result)

	fwNames := "ABCDE"
	dist := make([][]int, 5)
	for i := range dist {
		dist[i] = make([]int, 5)
		for j := range dist[i] {
			dist[i][j] = INF
		}
		dist[i][i] = 0
	}
	oneWay := []Edge{{0, 1, 3}, {0, 4, 7}, {1, 2, 2}, {1, 3, 6}, {2, 3, 1}, {3, 4, 2}, {4, 1, 4}, {4, 2, 8}}
	for _, e := range oneWay {
		dist[e.u][e.v] = e.w
	}
	floydWarshall(5, dist)
	fmt.Println("Floyd-Warshall:")
	for i := 0; i < 5; i++ {
		fmt.Printf("%c:", fwNames[i])
		for j := 0; j < 5; j++ {
			if dist[i][j] == INF {
				fmt.Print(" INF")
			} else {
				fmt.Print(" ", dist[i][j])
			}
		}
		fmt.Println()
	}
}
```

- In `bfs` the array `dist` also works as the visited mark. A node with −1 has not been reached yet, so it is set once and pushed once.
- In `dijkstra` the heap holds pairs of distance and node. The `settled` check skips old pairs whose node was already finished.
- `dist[u] + w < dist[v]` is the relaxation step from the core idea. It appears in all three weighted algorithms.
- In `bellmanFord` the outer loop runs at most n − 1 rounds and stops early when a round changes nothing. The last loop is the extra pass that detects a negative cycle.
- In `bellmanFord` the check that `dist[e.u]` is not the largest int skips edges that start at a node not reached yet. Without it the largest int plus a positive weight would overflow.
- Go has no ready made priority queue, so the Go version adds a small `MinHeap` type for `container/heap`.
- In `floydWarshall` the loop over `k` sits outside the loops over `i` and `j`. Swapping that order gives wrong answers.
- `main` prints 0 1 1 1 2 2 2 2 2 3 3 3 for BFS and A=0 B=4 C=2 D=7 E=5 F=8 G=8 H=9 for Dijkstra. Bellman-Ford prints S=0 A=6 B=7 C=4 D=2 T=11 and finds the X Y Z negative cycle. The Floyd-Warshall rows match the final matrix in section 6.

## 8. Time and Space Complexity

Here V is the number of nodes and E is the number of edges.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every path | exponential | O(V) | the number of paths grows like a factorial |
| BFS | O(V + E) | O(V) | each node and edge is handled once |
| Dijkstra with a heap | O((V + E) log V) | O(V + E) | each drop in dist pushes one heap entry |
| Dijkstra with an array | O(V²) | O(V) | scan all nodes to find the smallest |
| Bellman-Ford | O(V × E) | O(V) | V − 1 rounds over all E edges |
| Floyd-Warshall | O(V³) | O(V²) | three nested loops over V nodes |

Dijkstra pushes a new heap entry each time a `dist` drops. There are at most E such drops and each push or pop costs O(log E). E is at most V², so log E is at most 2 log V. That makes the total O((V + E) log V).

The array version skips the heap and scans all V nodes to find the smallest. It costs O(V²), which is better on very dense graphs where E is close to V².

Bellman-Ford is slower than Dijkstra but handles negative weights. Floyd-Warshall is fine up to a few hundred nodes. At V = 1,000 it already needs about a billion steps.

BFS, Dijkstra and Bellman-Ford store one value per node. Floyd-Warshall stores one value per pair, which is V² values. Storing the graph itself takes another O(V + E).

## 9. Common Mistakes

These are the bugs beginners hit most often with shortest paths.

- **Using BFS on a weighted graph.** BFS counts edges and ignores weights. Fix: use BFS only when every edge has the same weight.
- **Running Dijkstra with negative weights.** A settled node can later get a cheaper route that is never passed on. Fix: check the weights first and switch to Bellman-Ford if any is negative.
- **Not skipping old heap entries.** The same node can sit in the heap many times. Fix: skip a popped node that is already settled, or whose popped distance is bigger than `dist[u]`.
- **Overflow when adding to infinity.** The largest int plus a weight wraps round to a negative number. Fix: skip nodes that are still ∞, or use a smaller INF such as 10⁸ and a 64 bit type for big sums.
- **Wrong loop order in Floyd-Warshall.** Putting `k` inside the `i` and `j` loops uses values that are not ready yet. Fix: `k` must be the outermost loop.
- **Forgetting the negative cycle check.** With a negative cycle Bellman-Ford still returns numbers after V − 1 rounds, but they mean nothing. Fix: run one extra pass and report a cycle if anything still changes.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum cost, time or distance** to go from one place to another.
- The input is a graph, a grid or a list of roads, flights or cables with a cost on each.
- Every move costs the same: use BFS. Costs differ but none is negative: use Dijkstra.
- Some costs are negative or the question limits the number of edges: use Bellman-Ford.
- It asks about **every pair** of nodes and V is at most a few hundred: use Floyd-Warshall.

![Decision chart. Equal weights lead to BFS and every pair leads to Floyd-Warshall. No negative weight leads to Dijkstra and otherwise Bellman-Ford.](images/graphs-shortest-path/14-when-to-use-d5bd2b36.png)

*Three questions pick the right algorithm.*

### Classic Problems

- Shortest Path in Binary Matrix, LeetCode 1091 (BFS)
- Network Delay Time, LeetCode 743 (Dijkstra)
- Path With Minimum Effort, LeetCode 1631 (Dijkstra)
- Cheapest Flights Within K Stops, LeetCode 787 (Bellman-Ford with K + 1 rounds)
- Find the City With the Smallest Number of Neighbors at a Threshold Distance, LeetCode 1334 (Floyd-Warshall)

## 11. Key Takeaways

- A shortest path is the route with the smallest total weight, not the fewest edges.
- All four algorithms repeat one step called relaxation: if `dist[u] + w` beats `dist[v]`, lower `dist[v]`.
- BFS solves graphs where every edge costs the same in O(V + E).
- Dijkstra settles the closest node each time with a min-heap in O((V + E) log V). Every weight must be 0 or more.
- Bellman-Ford relaxes every edge V − 1 times in O(V × E). It allows negative weights and one extra pass detects a negative cycle.
- Floyd-Warshall gives every pair in O(V³) by trying each node as a middle stop, with k as the outer loop.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/network-delay-time.md) |
| 2 | [Cheapest Flights Within K Stops](https://leetcode.com/problems/cheapest-flights-within-k-stops/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/cheapest-flights-within-k-stops.md) |
| 3 | [Path with Maximum Probability](https://leetcode.com/problems/path-with-maximum-probability/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/path-with-maximum-probability.md) |
| 4 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/swim-in-rising-water.md) |
