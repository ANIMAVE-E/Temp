# Introduction to Max Flow / Min Cut

*Graphs › Max Flow / Min Cut*

> The theorem that the largest flow equals the smallest cut, and how to use it

Source: https://algorithmxlr8.io/dsa-topic/graphs-max-flow-min-cut

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-max-flow-min-cut-208485a5183fa4ea6e48.mp4)

[![Video lesson](images/graphs-max-flow-min-cut/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-max-flow-min-cut-208485a5183fa4ea6e48.mp4)

## Introduction

The **max flow min cut theorem** says that the most you can send from a source to a sink in a network is exactly equal to the cheapest way to cut the source off from the sink.

Think of a city water supply. Water goes from a reservoir to a tank through pipes of different sizes. The most water per minute you can deliver is the same number as the total size of the thinnest set of pipes you would have to close to stop the supply.

Two problems that look different give the same answer. One asks how much you can push through. The other asks how cheaply you can block it. That is why one max flow algorithm solves both, and why the theorem shows up in matching, segmentation and connectivity questions.

By the end you will be able to find the maximum flow and the minimum cut of a network by hand and in code.

![Network of five nodes. S, A and B are on the source side in blue. C and T are on the sink side. Cut capacity 2 + 1 + 2 = 5 equals the max flow 5](images/graphs-max-flow-min-cut/01-overview-312ad48f.png)

*The cheapest cut has capacity 5 and the maximum flow is also 5.*

## 1. The Problem It Solves

A **flow network** is a directed graph where every edge has a **capacity**, the most it can carry. One node is the **source** S, where everything starts. One node is the **sink** T, where everything ends.

Here is the network we will use through the whole doc. It has 5 nodes and 8 edges. The number on each edge is its capacity.

![Directed network: S to A 4, S to B 3, A to B 2, A to C 2, B to C 1, B to T 2, C to T 5, C to A 1](images/graphs-max-flow-min-cut/02-network-b371b69a.png)

*Our example network. Each number is the capacity of that edge.*

The question has two halves. How much can we send from S to T in total? And what is the cheapest set of edges to remove so that nothing can reach T from S?

### What a Cut Is

A **cut** splits all nodes into two groups. The **source side** holds S and the **sink side** holds T. Every other node goes to one side or the other.

The **capacity of a cut** is the total capacity of the edges that go from the source side to the sink side. Remove those edges and nothing can reach T any more.

### The Naive Way

The middle nodes A, B and C can each sit on either side. That gives 2 × 2 × 2 = 8 cuts. The naive way is to try all of them and keep the smallest.

| Source side | Edges going across | Capacity |
|---|---|---|
| S | S→A 4, S→B 3 | 7 |
| S, A | S→B 3, A→B 2, A→C 2 | 7 |
| S, B | S→A 4, B→C 1, B→T 2 | 7 |
| S, C | S→A 4, S→B 3, C→T 5, C→A 1 | 13 |
| S, A, B | A→C 2, B→C 1, B→T 2 | **5** |
| S, A, C | S→B 3, A→B 2, C→T 5 | 10 |
| S, B, C | S→A 4, B→T 2, C→T 5, C→A 1 | 12 |
| S, A, B, C | B→T 2, C→T 5 | 7 |

The smallest capacity is **5**. It belongs to the source side S, A and B. So the cheapest way to block the network costs 5.

### Why the Naive Way Is Slow

With V nodes there are 2 to the power V − 2 cuts. For only 50 nodes that is about 2.8 × 10¹⁴ cuts, far too many to check. We need a way to find the best cut without trying them all.

## 2. The Core Idea

Every unit of flow that starts at S and ends at T must cross from the source side to the sink side of any cut. So no flow can ever be bigger than any cut.

In our network the cut capacities are 5, 7, 10, 12 and 13. So every flow is at most 5. The theorem says the best flow actually reaches that smallest cut.

![Flow values from 0 up to 5 are all at most 5, cut capacities 5, 7, 10, 12, 13 are all at least 5, and they meet at max flow = min cut = 5](images/graphs-max-flow-min-cut/03-core-idea-7c615b10.png)

*Flows stay at or below 5 and cuts stay at or above 5. They meet at 5.*

> 💡 **Maximum flow = capacity of the minimum cut.** Find the max flow and the min cut comes for free.

The useful part is how we get the cut. We run a max flow algorithm. When it stops, the nodes we can still reach from S form the source side of a minimum cut. One extra search is all it takes.

So the slow search over 8 cuts, or 2.8 × 10¹⁴ cuts, turns into a normal polynomial time max flow.

## 3. Cuts and Cut Capacity

Only edges that point from the source side to the sink side count in the capacity. We call them **forward edges** of the cut. An edge that points from the sink side back to the source side is a **backward edge** and adds nothing.

Why ignore backward edges? Removing them is not needed to stop the flow. Water going back towards the source side cannot help anything reach T.

### The Minimum Cut

Take the source side S, A, B. The forward edges are A→C with 2, B→C with 1 and B→T with 2. The capacity is 2 + 1 + 2 = 5.

![S, A and B in blue against C and T in white. Forward edges A to C 2 and B to C 1 and B to T 2 add to 5. Backward edge C to A is ignored](images/graphs-max-flow-min-cut/05-cut-sab-303acabc.png)

*Cut S, A and B against C and T has capacity 5. The edge C → A points back and does not count.*

The edge C→A also crosses the line, but it points back into the source side. So we do not add its 1. If we did, we would get 6, which is wrong.

### Another Cut for Comparison

Now put only S and B on the source side. The forward edges are S→A with 4, B→C with 1 and B→T with 2. The capacity is 4 + 1 + 2 = 7.

![S and B in blue against A, C and T in white. Forward edges S to A 4 and B to C 1 and B to T 2 add to 7. A to B points back and is ignored](images/graphs-max-flow-min-cut/06-cut-sb-8b04f197.png)

*Cut S and B against A, C and T has capacity 7. A → B points back and does not count.*

Here A→B points from the sink side into the source side, so its 2 is ignored. The **minimum cut** is the cut with the smallest capacity. In our network it is the first one, with capacity 5.

> **Note:** A network can have more than one minimum cut with the same capacity. The theorem only promises that their capacity equals the max flow.

## 4. Flow and the Residual Graph

A **flow** gives every edge an amount between 0 and its capacity. At every node except S and T, the amount coming in equals the amount going out. This is called **flow conservation**.

The **value** of a flow is the total amount that leaves S. It is also the total that reaches T, because nothing is lost on the way.

### Residual Capacity

For an edge u→v with capacity c and flow f, the **residual capacity** forward is c − f, the room still left. There is also a residual capacity backward from v to u equal to f. Sending along it means taking back flow we sent earlier.

![Edge S to A with capacity 4 and flow 2: residual 2 left forward from S to A and 2 that can be undone from A to S](images/graphs-max-flow-min-cut/04-residual-a931b50f.png)

*Capacity 4 and flow 2 leave 2 units forward and 2 units to undo.*

The **residual graph** has an edge wherever the residual capacity is above 0. It shows every way the flow can still change.

### Augmenting Paths

An **augmenting path** is a path from S to T in the residual graph. Its **bottleneck** is the smallest residual capacity on it. We can add that much flow along the whole path.

The **Ford-Fulkerson** method keeps finding augmenting paths and adding their bottleneck until no path is left. **Edmonds-Karp** is Ford-Fulkerson where each path is found with BFS, so it is always a shortest path by number of edges. We use Edmonds-Karp in this doc.

> **Note:** The backward edges are what make the method correct. Without them an early bad choice can never be undone, and the total can get stuck below the true maximum.

## 5. Why the Theorem Holds

The proof has two halves. First we show that no flow beats any cut. Then we show that the finished algorithm gives a flow equal to some cut.

### No Flow Beats Any Cut

Pick any cut. The flow value equals the flow on forward edges of the cut minus the flow on backward edges. This is true because every unit that reaches T crossed the line one more time forward than backward.

The forward flow is at most the sum of the forward capacities, which is the cut capacity. The backward flow is at least 0. So the flow value is at most the cut capacity.

![Source side S, A and B sends 5 forward to sink side C and T and gets 0 back. Flow 5 − 0 = 5 is at most the capacity 5](images/graphs-max-flow-min-cut/07-flow-crosses-3a701477.png)

*Net flow across a cut is forward minus back, and it can never pass the cut capacity.*

For example, the final flow in our network is 5. Across the cut S, B the forward flow is 2 on S→A, 1 on B→C and 2 on B→T. That is 5, and the backward edge A→B carries 0. So 5 ≤ 7, as promised.

### The Algorithm Ends on a Tight Cut

When no augmenting path is left, let R be the set of nodes reachable from S in the residual graph. T is not in R, otherwise a path would exist. So R and the rest form a cut.

- Every forward edge u→v with u in R and v outside is **full**. If it had room left, v would be reachable and inside R.
- Every backward edge v→u with v outside and u in R carries **0 flow**. If it carried flow, the undo edge u→v would have room, and v would be in R again.
- So the flow value is the full forward capacity minus 0. That is exactly the capacity of this cut.

Put both halves together. The flow cannot be bigger than the min cut. Yet it equals the capacity of one cut, so that cut must be a minimum cut and the flow must be a maximum flow.

> 💡 When no augmenting path is left, the reachable set R gives a cut whose capacity equals the flow. That cut **proves** the flow is maximum.

## 6. Step by Step Example

Let us run Edmonds-Karp on our network and then read off the min cut. Each edge label shows **flow/capacity**. Blue nodes lie on the path found in that round.

BFS looks at neighbours in a fixed order: S first and then A, B, C and T. All flows start at 0.

### First Path Through B

BFS from S reaches A and B. From B it reaches T. The path S→B→T has only 2 edges, so BFS finds it first.

The bottleneck is the smaller of 3 and 2, which is 2. We add 2 units. B→T is now full. The flow is **2**.

![Flow after round 1. S to B carries 2 of 3 and B to T carries 2 of 2. Path S to B to T in blue. Flow 2](images/graphs-max-flow-min-cut/08-path-1-3d2d184a.png)

*Round 1 sends 2 along S → B → T and fills B → T.*

### Second Path Through A and C

B→T is full, so T must be reached another way. Both S→A→C→T and S→B→C→T have 3 edges. A comes off the BFS queue before B, so C is reached through A first.

The bottleneck is the smallest of 4, 2 and 5, which is 2. We add 2 units. A→C is now full. The flow is 2 + 2 = **4**.

![Flow after round 2. S to A carries 2 of 4 and A to C carries 2 of 2 and C to T carries 2 of 5. Flow 4](images/graphs-max-flow-min-cut/09-path-2-13c8ed33.png)

*Round 2 sends 2 along S → A → C → T and fills A → C.*

### Third Path Through B and C

A→C is full now. S→B still has 1 left and B→C has 1 left. C→T has 5 − 2 = 3 left. So BFS finds S→B→C→T.

The bottleneck is the smallest of 1, 1 and 3, which is 1. We add 1 unit. S→B and B→C are now full. The flow is 4 + 1 = **5**.

![Flow after round 3. S to B carries 3 of 3 and B to C carries 1 of 1 and C to T carries 3 of 5. Flow 5](images/graphs-max-flow-min-cut/10-path-3-40aad26f.png)

*Round 3 sends 1 along S → B → C → T. The flow reaches 5.*

### No Path Is Left

From S only S→A has room, 2 units. From A the only new node it can reach is B, through A→B with 2 units of room. From B every edge forward is full, and the undo edge B→S leads back to S. C and T are never reached, so the algorithm stops with flow 5.

| Round | Path found | Bottleneck | Flow | Edges that become full |
|---|---|---|---|---|
| 1 | S → B → T | min(3, 2) = 2 | 2 | B→T |
| 2 | S → A → C → T | min(4, 2, 5) = 2 | 4 | A→C |
| 3 | S → B → C → T | min(1, 1, 3) = 1 | 5 | S→B, B→C |
| 4 | none, T not reached | none | **5** | stop |

### Read the Minimum Cut

The last search reached S, A and B. That is the source side. C and T are the sink side.

![Residual graph after max flow. S reaches A with 2 left and A reaches B with 2 left. A to C and B to C and B to T are full. C and T are not reached. Min cut 2 + 1 + 2 = 5](images/graphs-max-flow-min-cut/11-final-reach-7865a010.png)

*The last search reaches S, A, B. The full edges leaving them form the min cut.*

Three original edges go from S, A and B to C and T. They are A→C with 2, B→C with 1 and B→T with 2. Their capacity is 2 + 1 + 2 = **5**. That is the max flow, and it matches the smallest row in the table of all 8 cuts.

## 7. Code Implementation

`maxFlow` runs Edmonds-Karp on a capacity matrix and returns the maximum flow. It changes `residual` in place. `minCut` then searches the residual graph from the source and returns every original edge that goes from a reached node to an unreached one.

C# uses PascalCase names (`MaxFlow`, `MinCut`). Python uses snake_case names: `max_flow`, `min_cut` and `original_cap`. S is node 0 and T is node 4. A, B and C are nodes 1 to 3.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <string>
#include <algorithm>
#include <climits>
using namespace std;

int maxFlow(int n, int s, int t, vector<vector<int>>& residual) {
    int flow = 0;
    while (true) {
        vector<int> parent(n, -1);
        parent[s] = s;
        queue<int> q;
        q.push(s);
        while (!q.empty() && parent[t] == -1) {
            int u = q.front();
            q.pop();
            for (int v = 0; v < n; v++) {
                if (parent[v] == -1 && residual[u][v] > 0) {
                    parent[v] = u;
                    q.push(v);
                }
            }
        }
        if (parent[t] == -1) break;
        int bottleneck = INT_MAX;
        for (int v = t; v != s; v = parent[v]) {
            bottleneck = min(bottleneck, residual[parent[v]][v]);
        }
        for (int v = t; v != s; v = parent[v]) {
            residual[parent[v]][v] -= bottleneck;
            residual[v][parent[v]] += bottleneck;
        }
        flow += bottleneck;
    }
    return flow;
}

vector<pair<int, int>> minCut(int n, int s, vector<vector<int>>& residual, vector<vector<int>>& originalCap) {
    vector<bool> reach(n, false);
    queue<int> q;
    q.push(s);
    reach[s] = true;
    while (!q.empty()) {
        int u = q.front();
        q.pop();
        for (int v = 0; v < n; v++) {
            if (!reach[v] && residual[u][v] > 0) {
                reach[v] = true;
                q.push(v);
            }
        }
    }
    vector<pair<int, int>> cut;
    for (int u = 0; u < n; u++) {
        if (!reach[u]) continue;
        for (int v = 0; v < n; v++) {
            if (!reach[v] && originalCap[u][v] > 0) cut.push_back({u, v});
        }
    }
    return cut;
}

int main() {
    int n = 5, s = 0, t = 4;
    vector<string> name = {"S", "A", "B", "C", "T"};
    vector<vector<int>> originalCap(n, vector<int>(n, 0));
    originalCap[0][1] = 4;
    originalCap[0][2] = 3;
    originalCap[1][2] = 2;
    originalCap[1][3] = 2;
    originalCap[2][3] = 1;
    originalCap[2][4] = 2;
    originalCap[3][4] = 5;
    originalCap[3][1] = 1;
    vector<vector<int>> residual = originalCap;
    int flow = maxFlow(n, s, t, residual);
    cout << "Max flow = " << flow << "\n";
    int total = 0;
    for (auto& e : minCut(n, s, residual, originalCap)) {
        cout << "Cut edge " << name[e.first] << " -> " << name[e.second] << " capacity " << originalCap[e.first][e.second] << "\n";
        total += originalCap[e.first][e.second];
    }
    cout << "Min cut capacity = " << total << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static int maxFlow(int n, int s, int t, int[][] residual) {
        int flow = 0;
        while (true) {
            int[] parent = new int[n];
            Arrays.fill(parent, -1);
            parent[s] = s;
            Queue<Integer> q = new LinkedList<>();
            q.add(s);
            while (!q.isEmpty() && parent[t] == -1) {
                int u = q.poll();
                for (int v = 0; v < n; v++) {
                    if (parent[v] == -1 && residual[u][v] > 0) {
                        parent[v] = u;
                        q.add(v);
                    }
                }
            }
            if (parent[t] == -1) break;
            int bottleneck = Integer.MAX_VALUE;
            for (int v = t; v != s; v = parent[v]) {
                bottleneck = Math.min(bottleneck, residual[parent[v]][v]);
            }
            for (int v = t; v != s; v = parent[v]) {
                residual[parent[v]][v] -= bottleneck;
                residual[v][parent[v]] += bottleneck;
            }
            flow += bottleneck;
        }
        return flow;
    }

    static List<int[]> minCut(int n, int s, int[][] residual, int[][] originalCap) {
        boolean[] reach = new boolean[n];
        Queue<Integer> q = new LinkedList<>();
        q.add(s);
        reach[s] = true;
        while (!q.isEmpty()) {
            int u = q.poll();
            for (int v = 0; v < n; v++) {
                if (!reach[v] && residual[u][v] > 0) {
                    reach[v] = true;
                    q.add(v);
                }
            }
        }
        List<int[]> cut = new ArrayList<>();
        for (int u = 0; u < n; u++) {
            if (!reach[u]) continue;
            for (int v = 0; v < n; v++) {
                if (!reach[v] && originalCap[u][v] > 0) cut.add(new int[]{u, v});
            }
        }
        return cut;
    }

    public static void main(String[] args) {
        int n = 5, s = 0, t = 4;
        String[] name = {"S", "A", "B", "C", "T"};
        int[][] originalCap = new int[n][n];
        originalCap[0][1] = 4;
        originalCap[0][2] = 3;
        originalCap[1][2] = 2;
        originalCap[1][3] = 2;
        originalCap[2][3] = 1;
        originalCap[2][4] = 2;
        originalCap[3][4] = 5;
        originalCap[3][1] = 1;
        int[][] residual = new int[n][];
        for (int i = 0; i < n; i++) residual[i] = originalCap[i].clone();
        int flow = maxFlow(n, s, t, residual);
        System.out.println("Max flow = " + flow);
        int total = 0;
        for (int[] e : minCut(n, s, residual, originalCap)) {
            System.out.println("Cut edge " + name[e[0]] + " -> " + name[e[1]] + " capacity " + originalCap[e[0]][e[1]]);
            total += originalCap[e[0]][e[1]];
        }
        System.out.println("Min cut capacity = " + total);
    }
}

```

**python**

```python
from collections import deque


def max_flow(n, s, t, residual):
    flow = 0
    while True:
        parent = [-1] * n
        parent[s] = s
        q = deque([s])
        while q and parent[t] == -1:
            u = q.popleft()
            for v in range(n):
                if parent[v] == -1 and residual[u][v] > 0:
                    parent[v] = u
                    q.append(v)
        if parent[t] == -1:
            break
        bottleneck = float("inf")
        v = t
        while v != s:
            bottleneck = min(bottleneck, residual[parent[v]][v])
            v = parent[v]
        v = t
        while v != s:
            residual[parent[v]][v] -= bottleneck
            residual[v][parent[v]] += bottleneck
            v = parent[v]
        flow += bottleneck
    return flow


def min_cut(n, s, residual, original_cap):
    reach = [False] * n
    reach[s] = True
    q = deque([s])
    while q:
        u = q.popleft()
        for v in range(n):
            if not reach[v] and residual[u][v] > 0:
                reach[v] = True
                q.append(v)
    cut = []
    for u in range(n):
        if not reach[u]:
            continue
        for v in range(n):
            if not reach[v] and original_cap[u][v] > 0:
                cut.append((u, v))
    return cut


if __name__ == "__main__":
    n, s, t = 5, 0, 4
    name = ["S", "A", "B", "C", "T"]
    original_cap = [[0] * n for _ in range(n)]
    original_cap[0][1] = 4
    original_cap[0][2] = 3
    original_cap[1][2] = 2
    original_cap[1][3] = 2
    original_cap[2][3] = 1
    original_cap[2][4] = 2
    original_cap[3][4] = 5
    original_cap[3][1] = 1
    residual = [row[:] for row in original_cap]
    flow = max_flow(n, s, t, residual)
    print("Max flow =", flow)
    total = 0
    for u, v in min_cut(n, s, residual, original_cap):
        print("Cut edge", name[u], "->", name[v], "capacity", original_cap[u][v])
        total += original_cap[u][v]
    print("Min cut capacity =", total)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int MaxFlow(int n, int s, int t, int[,] residual)
    {
        int flow = 0;
        while (true)
        {
            int[] parent = new int[n];
            for (int i = 0; i < n; i++) parent[i] = -1;
            parent[s] = s;
            Queue<int> q = new Queue<int>();
            q.Enqueue(s);
            while (q.Count > 0 && parent[t] == -1)
            {
                int u = q.Dequeue();
                for (int v = 0; v < n; v++)
                {
                    if (parent[v] == -1 && residual[u, v] > 0)
                    {
                        parent[v] = u;
                        q.Enqueue(v);
                    }
                }
            }
            if (parent[t] == -1) break;
            int bottleneck = int.MaxValue;
            for (int v = t; v != s; v = parent[v])
            {
                bottleneck = Math.Min(bottleneck, residual[parent[v], v]);
            }
            for (int v = t; v != s; v = parent[v])
            {
                residual[parent[v], v] -= bottleneck;
                residual[v, parent[v]] += bottleneck;
            }
            flow += bottleneck;
        }
        return flow;
    }

    static List<int[]> MinCut(int n, int s, int[,] residual, int[,] originalCap)
    {
        bool[] reach = new bool[n];
        Queue<int> q = new Queue<int>();
        q.Enqueue(s);
        reach[s] = true;
        while (q.Count > 0)
        {
            int u = q.Dequeue();
            for (int v = 0; v < n; v++)
            {
                if (!reach[v] && residual[u, v] > 0)
                {
                    reach[v] = true;
                    q.Enqueue(v);
                }
            }
        }
        List<int[]> cut = new List<int[]>();
        for (int u = 0; u < n; u++)
        {
            if (!reach[u]) continue;
            for (int v = 0; v < n; v++)
            {
                if (!reach[v] && originalCap[u, v] > 0) cut.Add(new int[] { u, v });
            }
        }
        return cut;
    }

    static void Main()
    {
        int n = 5, s = 0, t = 4;
        string[] name = { "S", "A", "B", "C", "T" };
        int[,] originalCap = new int[n, n];
        originalCap[0, 1] = 4;
        originalCap[0, 2] = 3;
        originalCap[1, 2] = 2;
        originalCap[1, 3] = 2;
        originalCap[2, 3] = 1;
        originalCap[2, 4] = 2;
        originalCap[3, 4] = 5;
        originalCap[3, 1] = 1;
        int[,] residual = (int[,])originalCap.Clone();
        int flow = MaxFlow(n, s, t, residual);
        Console.WriteLine("Max flow = " + flow);
        int total = 0;
        foreach (int[] e in MinCut(n, s, residual, originalCap))
        {
            Console.WriteLine("Cut edge " + name[e[0]] + " -> " + name[e[1]] + " capacity " + originalCap[e[0], e[1]]);
            total += originalCap[e[0], e[1]];
        }
        Console.WriteLine("Min cut capacity = " + total);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func maxFlow(n, s, t int, residual [][]int) int {
	flow := 0
	for {
		parent := make([]int, n)
		for i := range parent {
			parent[i] = -1
		}
		parent[s] = s
		q := []int{s}
		for len(q) > 0 && parent[t] == -1 {
			u := q[0]
			q = q[1:]
			for v := 0; v < n; v++ {
				if parent[v] == -1 && residual[u][v] > 0 {
					parent[v] = u
					q = append(q, v)
				}
			}
		}
		if parent[t] == -1 {
			break
		}
		bottleneck := math.MaxInt32
		for v := t; v != s; v = parent[v] {
			if residual[parent[v]][v] < bottleneck {
				bottleneck = residual[parent[v]][v]
			}
		}
		for v := t; v != s; v = parent[v] {
			residual[parent[v]][v] -= bottleneck
			residual[v][parent[v]] += bottleneck
		}
		flow += bottleneck
	}
	return flow
}

func minCut(n, s int, residual, originalCap [][]int) [][2]int {
	reach := make([]bool, n)
	reach[s] = true
	q := []int{s}
	for len(q) > 0 {
		u := q[0]
		q = q[1:]
		for v := 0; v < n; v++ {
			if !reach[v] && residual[u][v] > 0 {
				reach[v] = true
				q = append(q, v)
			}
		}
	}
	cut := [][2]int{}
	for u := 0; u < n; u++ {
		if !reach[u] {
			continue
		}
		for v := 0; v < n; v++ {
			if !reach[v] && originalCap[u][v] > 0 {
				cut = append(cut, [2]int{u, v})
			}
		}
	}
	return cut
}

func main() {
	n, s, t := 5, 0, 4
	name := []string{"S", "A", "B", "C", "T"}
	originalCap := make([][]int, n)
	for i := range originalCap {
		originalCap[i] = make([]int, n)
	}
	originalCap[0][1] = 4
	originalCap[0][2] = 3
	originalCap[1][2] = 2
	originalCap[1][3] = 2
	originalCap[2][3] = 1
	originalCap[2][4] = 2
	originalCap[3][4] = 5
	originalCap[3][1] = 1
	residual := make([][]int, n)
	for i := range residual {
		residual[i] = append([]int{}, originalCap[i]...)
	}
	flow := maxFlow(n, s, t, residual)
	fmt.Println("Max flow =", flow)
	total := 0
	for _, e := range minCut(n, s, residual, originalCap) {
		fmt.Println("Cut edge", name[e[0]], "->", name[e[1]], "capacity", originalCap[e[0]][e[1]])
		total += originalCap[e[0]][e[1]]
	}
	fmt.Println("Min cut capacity =", total)
}

```

- `residual` starts as a copy of `originalCap`. We keep the original so that the cut can be measured at the end.
- `parent[v] = -1` means v is not reached yet. BFS stops as soon as T gets a parent.
- The first walk back from T over `parent` finds the bottleneck. The second walk subtracts it forward and adds it to the undo direction.
- When a real edge already exists in the undo direction, the two simply add up. In the example `residual[C][A]` becomes 1 + 2 = 3 after round 2.
- `minCut` runs one more BFS over edges with `residual[u][v] > 0`. The nodes it marks in `reach` are the source side.
- A cut edge is an edge with `originalCap[u][v] > 0` from a reached u to an unreached v. We print its original capacity, because its residual is 0.
- The program prints `Max flow = 5`, the cut edges A → C 2, B → C 1 and B → T 2, and `Min cut capacity = 5`, the same as the dry run.

## 8. Applications

Most uses of this theorem are not about pipes at all. You build a network so that every cut stands for a choice. Then the minimum cut is the best choice.

![Min cut leads to image segmentation, project selection, edge connectivity and bipartite matching](images/graphs-max-flow-min-cut/12-applications-86a25f26.png)

*Four common problems that become a minimum cut.*

### Image Segmentation

Each pixel is a node. The source stands for foreground and the sink for background. An edge from S to a pixel says how much it looks like foreground, and an edge to T says how much it looks like background.

Edges between neighbouring pixels are heavy when the two pixels look alike. The min cut puts every pixel on one side. It pays for the weakest preferences and the fewest strong neighbour links, which gives a clean outline.

### Project Selection

Each project has a profit, which can be negative. Some projects need others first. Connect S to every project with positive profit using that profit. Connect every project with negative profit to T using its cost. Add an edge with huge capacity from a project to each project it needs.

The best total profit is the **sum of all positive profits minus the min cut**. Say project P earns 5 and needs project X. X has a profit of −3, so it costs 3. The edges are S→P with 5, P→X with a huge capacity and X→T with 3. The min cut is 3, from removing X→T, so the best profit is 5 − 3 = 2. If X cost 7, the min cut would be 5 from S→P, and the best profit would be 0, which means skip both.

### Connectivity and Matching

- **Edge connectivity**: give every edge capacity 1. The max flow is the number of paths that share no edge, and it equals the fewest edges you must remove to separate S from T.
- **Vertex connectivity**: split every node into an in node and an out node joined by an edge of capacity 1. Now removing a node is the same as cutting an edge.
- **Bipartite matching**: join S to every left node and every right node to T, all with capacity 1. The max flow is the largest matching, and the min cut gives the smallest set of nodes that touches every edge.
- **Baseball elimination**: a min cut decides whether a team can still finish first given the games left.

## 9. Time and Space Complexity

Finding the min cut costs the same as finding the max flow plus one search. V is the number of nodes and E is the number of edges.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every cut (naive) | Exponential | O(V) | 2 to the power V − 2 cuts, each costs O(E) |
| Edmonds-Karp, adjacency list | O(V × E²) | O(V + E) | At most O(V × E) paths, each BFS costs O(V + E) |
| Edmonds-Karp, matrix (our code) | O(V³ × E) | O(V²) | At most O(V × E) paths, each BFS scans V² cells |
| Read the min cut after the flow | O(V²) matrix, O(V + E) list | O(V) | One BFS plus one pass over the edges |
| Dinic | O(V² × E) | O(V + E) | Faster max flow, the cut is read the same way |

Edmonds-Karp always picks a shortest path. A known result says this limits the number of rounds to O(V × E), whatever the capacities are.

The matrix version is the easiest to write and is fine for a few hundred nodes. For large sparse graphs use an adjacency list with paired reverse edges, or Dinic.

Space is O(V²) in our code because of the two matrices. The cut search itself only needs the `reach` array and a queue.

## 10. Common Mistakes

These are the bugs beginners hit most often with max flow and min cut.

- **Counting backward edges in the cut.** Adding C→A would make our min cut 6 instead of 5. Fix: add only edges that go from the source side to the sink side.
- **Measuring cut edges with residual values.** Every cut edge is full, so its residual is 0 and the total comes out as 0. Fix: keep a copy of the original capacities and sum those.
- **Reading the cut before the flow is maximum.** If an augmenting path still exists, T is reachable and there is no valid cut. Fix: run the search only after max flow finishes.
- **Forgetting the undo update.** Without `residual[v][u] += bottleneck` an early bad path can never be fixed. Fix: update both directions on every path.
- **Searching only original edges for the source side.** Some nodes are reachable only through undo edges. Fix: search over the residual matrix, which already holds both directions.
- **Putting capacities on nodes directly.** The algorithm only limits edges. Fix: split a node into in and out parts joined by an edge with the node's capacity.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **most** that can travel from one point to another through links with limits.
- It asks for the **cheapest set of edges or nodes to remove** so that two things are no longer connected.
- It asks to split items into two groups where each item has a cost for each group and some pairs cost extra if split.
- It asks for the number of paths that share no edge, or for a largest matching between two sets.
- The graph is small enough for a polynomial but not exponential search, often up to a few hundred or thousand nodes.

![Decision chart. Sending the most from a source to a sink means max flow. The cheapest way to separate two things means min cut, which equals max flow. Otherwise try another pattern](images/graphs-max-flow-min-cut/13-when-to-use-3b4a4f86.png)

*Sending the most means max flow. Separating cheaply means min cut.*

### Classic Problems

- Download Speed, CSES (maximum flow)
- Police Chase, CSES (print the edges of a minimum cut)
- School Dance, CSES (bipartite matching with max flow)
- Minimum Cut, Kattis (print the source side of a min cut)
- Project selection or maximum closure (profit minus min cut)

## 12. Key Takeaways

- A cut splits the nodes into a source side with S and a sink side with T. Its capacity is the sum of edges going from the source side to the sink side.
- Any flow is at most any cut, because all flow must cross the line.
- The max flow min cut theorem says the largest flow equals the smallest cut capacity. In our network both are 5.
- After max flow, the nodes reachable from S in the residual graph are the source side of a minimum cut.
- Measure the cut with the original capacities. Backward edges never count.
- Edmonds-Karp runs in O(V × E²) with an adjacency list. Reading the cut adds only one search.
- Many problems become a min cut once you build the right network: segmentation, project selection, connectivity and matching.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Maximum Students Taking Exam](https://leetcode.com/problems/maximum-students-taking-exam/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/maximum-students-taking-exam.md) |
